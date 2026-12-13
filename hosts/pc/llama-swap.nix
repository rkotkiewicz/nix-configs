{ pkgs, lib, ... }:
let
  llama-cpp = pkgs.llama-cpp.override { rocmSupport = true; };
  llama-server = lib.getExe' llama-cpp "llama-server";

  mkModelCmd =
    {
      name,
      repo,
      file,
      extraArgs ? "",
    }:
    ''
      bash -o pipefail -c '${llama-server} \
        --host 127.0.0.1 \
        --port ''${PORT} \
        --hf-repo ${repo} \
        --hf-file ${file} \
        --gpu-layers 999 \
        --flash-attn on \
        --cache-type-k q8_0 \
        --cache-type-v q8_0 \
        --jinja \
        --no-webui \
        ${extraArgs} \
        2>&1 | logger -t llama-server-${name}'
    '';
in
{
  services.llama-swap = {
    enable = true;
    port = 9292;
    listenAddress = "127.0.0.1";
    settings = {
      captureBuffer = 0;
      globalTTL = 900;
      healthCheckTimeout = 300;
      models = {
        "qwen4-35b" = {
          cmd = mkModelCmd {
            name = "qwen4-35b";
            repo = "unsloth/Qwen4-35B-A3B-GGUF";
            file = "UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf";
            extraArgs = "--ctx-size 32768";
          };
          aliases = [
            "qwen4:35b-a3b-q4_K_M"
            "qwen4:35b"
          ];
        };
        "qwen3-8b" = {
          cmd = mkModelCmd {
            name = "qwen3-8b";
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-Q4_K_M.gguf";
            extraArgs = "--ctx-size 32768";
          };
          aliases = [ "qwen3:8b" ];
        };
        "qwen3-8b-q8" = {
          cmd = mkModelCmd {
            name = "qwen3-8b-q8";
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-Q8_0.gguf";
            extraArgs = "--ctx-size 32768";
          };
          aliases = [ "qwen3:8b-q8" ];
        };
        "qwen3-8b-bf16" = {
          cmd = mkModelCmd {
            name = "qwen3-8b-bf16";
            repo = "unsloth/Qwen3-8B-GGUF";
            file = "Qwen3-8B-BF16.gguf";
            extraArgs = "--ctx-size 32768";
          };
          aliases = [ "qwen3:8b-bf16" ];
        };
      };
    };
  };
}
