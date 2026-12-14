{ pkgs, lib, ... }:
let
  llama-cpp = pkgs.llama-cpp.override { rocmSupport = true; };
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
              "99"
              "--ctx-size"
              "65536"
              "--cache-type-k"
              "q8_0"
              "--cache-type-v"
              "q8_0"
              "--temp"
              "1.0"
              "--top-p"
              "0.95"
              "--top-k"
              "20"
              "--min-p"
              "0.0"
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
