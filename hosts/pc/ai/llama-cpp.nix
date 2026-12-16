{
  pkgs,
  lib,
  config,
}:
(pkgs.llama-cpp.override {
  rocmSupport = true;
  rocmGpuTargets = [ "gfx1100" ];
}).overrideAttrs
  (old: {
    version = "rdna-boosts-8e821c729";
    src = pkgs.fetchFromGitHub {
      owner = "ggml-org";
      repo = "llama.cpp";
      rev = "8e821c729";
      hash = "sha256-BNCDc/h6B/Fa7Ghl0SeZwgvZN33rd2o8+wjdTUBkDrM=";
    };
    patches = (old.patches or [ ]) ++ [
      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/stew675/llama-cpp-rdna-boosts/090bb2f/rdna-boosts-all.patch";
        hash = "sha256-xEeGQc5scoyyoP2yefhhKHBeOAuoJDHaxucFmnvllTI=";
      })
    ];
    # ccacheStdenv only wraps stdenv's gcc, while CMake invokes hipClang
    # directly, so route HIP compilations through ccache explicitly.
    # GGML_CCACHE must stay off: when it finds a ccache binary it sets a
    # global RULE_LAUNCH_COMPILE prefix for every language (HIP included),
    # which would nest ccache in ccache. The outer ccache then sets
    # CCACHE_DISABLE for the inner one and marks the call uncacheable, so
    # HIP objects would never be cached.
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.ccache ];
    cmakeFlags = (old.cmakeFlags or [ ]) ++ [
      (lib.cmakeBool "GGML_CCACHE" false)
      (lib.cmakeFeature "CMAKE_HIP_COMPILER_LAUNCHER" "ccache")
    ];
    # The rdna-boosts patch adds the ggml-multi-ar target, but links only
    # ggml-base and hip::host. Its sources include the HIP common headers,
    # which need <hipblas/hipblas.h>; outside /opt/rocm those only appear
    # when the target links roc::hipblas and roc::rocblas.
    postPatch = (old.postPatch or "") + ''
      substituteInPlace ggml/src/ggml-hip/CMakeLists.txt \
        --replace-fail \
          'target_link_libraries(ggml-multi-ar PRIVATE ggml-base hip::host stdc++)' \
          'target_link_libraries(ggml-multi-ar PRIVATE ggml-base hip::host roc::hipblas roc::rocblas stdc++)'
    '';
    # Keep ninja going after a failed (e.g. OOM-killed) unit, so a retry
    # only has to redo what is still missing from the cache.
    ninjaFlags = (old.ninjaFlags or [ ]) ++ [
      "-k"
      "0"
    ];
    env = (old.env or { }) // {
      CCACHE_DIR = toString config.programs.ccache.cacheDir;
      CCACHE_COMPRESS = "1";
      CCACHE_MAXSIZE = "20G";
      CCACHE_SLOPPINESS = "random_seed";
      CCACHE_UMASK = "007";
    };
  })
