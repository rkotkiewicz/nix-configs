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
    version = "v20-96585a55b-r689";
    src = pkgs.fetchFromGitHub {
      owner = "ggml-org";
      repo = "llama.cpp";
      rev = "96585a55b40f7262bffabb0093e13ed3de24f4e7";
      hash = "sha256-XeB7mPlwEAcR1K6VL1Mxm9ELfjeCmSndbgrrgQwOaw4=";
    };
    patches = (old.patches or [ ]) ++ [
      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/stew675/llama-cpp-rdna-boosts/v20-96585a55b-r689/rdna-boosts-all.patch";
        hash = "sha256-0tVuG2WBYTT3Hwiana1Xio+WPLnuENiCSLEwfrfmjjE=";
      })
    ];
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.ccache ];
    cmakeFlags = (old.cmakeFlags or [ ]) ++ [
      (lib.cmakeBool "GGML_CCACHE" false)
      (lib.cmakeFeature "CMAKE_HIP_COMPILER_LAUNCHER" "ccache")
    ];
    postPatch = (old.postPatch or "") + ''
      substituteInPlace ggml/src/ggml-hip/CMakeLists.txt \
        --replace-fail \
          'target_link_libraries(ggml-multi-ar PRIVATE ggml-base hip::host stdc++)' \
          'target_link_libraries(ggml-multi-ar PRIVATE ggml-base hip::host roc::hipblas roc::rocblas stdc++)'
    '';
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
