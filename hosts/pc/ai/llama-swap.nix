{
  pkgs,
  lib,
  config,
  ...
}:
let
  llama-cpp =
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
      });
  llama-server = lib.getExe' llama-cpp "llama-server";

  mkModelCmd =
    {
      repo,
      file ? null,
      args ? [ ],
    }:
    lib.concatStringsSep " " (
      [
        llama-server
        "--hf-repo"
        repo
      ]
      ++ lib.optionals (file != null) [
        "--hf-file"
        file
      ]
      ++ [
        "--host"
        "127.0.0.1"
        "--port"
        "\${PORT}"
        "--jinja"
        "--no-webui"
      ]
      ++ args
    );

  qwen3Args = ctxSize: [
    "--gpu-layers"
    "999"
    "--flash-attn"
    "on"
    "--cache-type-k"
    "q8_0"
    "--cache-type-v"
    "q8_0"
    "--ctx-size"
    (toString ctxSize)
  ];
in
{
  services.llama-swap = {
    enable = true;
    port = 9292;
    listenAddress = "127.0.0.1";
    settings = {
      captureBuffer = 0;
      globalTTL = 900;
      healthCheckTimeout = 1800;
      logToStdout = "proxy,upstream";
      models = {
        "qwen4-35b" = {
          cmd = mkModelCmd {
            repo = "unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS";
            args = [
              "--spec-type"
              "draft-mtp"
              "--spec-draft-n-max"
              "2"
              # mmap makes the ROCm host-to-device copy of every tensor pathological:
              # loading the 19 GiB GPU buffer from a file mapping burned 20+ min of CPU
              # and never finished. Staging through pinned host buffers takes ~8 s.
              "--load-mode"
              "none"
              "-ot"
              "per_layer_token_embd=CPU"
              "--gpu-layers"
              "40"
              "--ctx-size"
              "65536"
              "--cache-type-k"
              "q4_0"
              "--cache-type-v"
              "q4_0"
              "--temp"
              "1.0"
              "--top-p"
              "0.95"
              "--top-k"
              "20"
              "--min-p"
              "0.0"
              "--no-mmproj"
              "--parallel"
              "1"
            ];
          };
          aliases = [
            "qwen4:35b-a3b"
            "qwen4:35b"
          ];
        };
        "qwen3-8b" = {
          cmd = mkModelCmd {
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-Q4_K_M.gguf";
            args = qwen3Args 32768;
          };
          aliases = [ "qwen3:8b" ];
        };
        "qwen3-8b-q8" = {
          cmd = mkModelCmd {
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-Q8_0.gguf";
            args = qwen3Args 32768;
          };
          aliases = [ "qwen3:8b-q8" ];
        };
        "qwen3-8b-bf16" = {
          cmd = mkModelCmd {
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-BF16.gguf";
            args = qwen3Args 32768;
          };
          aliases = [ "qwen3:8b-bf16" ];
        };
        "qwen3-8b-bf16-4k" = {
          cmd = mkModelCmd {
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-BF16.gguf";
            args = qwen3Args 32768 ++ [
              "--batch-size"
              "4096"
              "--ubatch-size"
              "4096"
            ];
          };
          aliases = [ "qwen3:8b-bf16-4k" ];
        };
      };
    };
  };
}
