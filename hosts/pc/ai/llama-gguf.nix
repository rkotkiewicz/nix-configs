# Curated GGUF weights pinned in the Nix store (store-first policy:
# local-notes/plan-models-store.md). Each file is a fixed-output fetchurl keyed
# by HF commit rev + content sha256, so equal content (the shared Qwen4 engram
# shard) maps to a single store path.
{ pkgs }:
let
  gguf =
    {
      repo,
      rev,
      file,
      hash,
    }:
    pkgs.fetchurl {
      url = "https://huggingface.co/${repo}/resolve/${rev}/${file}";
      inherit hash;
    };

  qwen4 = {
    repo = "unsloth/Qwen4-35B-A3B-GGUF";
    rev = "3260a77d6f04ad2a5b227b1915b6a1d148140fad";
  };

  # Engram table shard; identical LFS blob in UD-IQ4_XS and UD-Q3_K_XL (~10.7 GiB).
  qwen4Engram = gguf {
    inherit (qwen4) repo rev;
    file = "UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf";
    hash = "sha256-QZuThW55pvIzgWDZjTtrdQQsV3hq+SwwEEBbe4CNxLQ=";
  };
in
{
  "qwen4-short" = {
    main = gguf {
      inherit (qwen4) repo rev;
      file = "UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf";
      hash = "sha256-msHW0gdlavRXVx96zQaJbwrxpxxAzRTqHJnSwdK9GDI=";
    };
    shards = [ qwen4Engram ];
  };

  "qwen4-long" = {
    main = gguf {
      inherit (qwen4) repo rev;
      file = "UD-Q3_K_XL/Qwen4-35B-A3B-UD-Q3_K_XL-00001-of-00002.gguf";
      hash = "sha256-j3Tw1andqRTF3CBGJJAC1SnNu4QVVVlRSSF3nWi2GBA=";
    };
    shards = [ qwen4Engram ];
  };

  "qwen3.8-27b" = {
    main = gguf {
      repo = "unsloth/Qwen3.8-27B-GGUF";
      rev = "4af51b3542f775b0a8e4b310bfb3f17e01c306c9";
      file = "Qwen3.8-27B-UD-Q4_K_XL.gguf";
      hash = "sha256-Kl81ZfOc+IUQPaWRGCwSZtpkdFc3tCtFL9PmdTafEhE=";
    };
  };

  "qwen3-8b" = {
    main = gguf {
      repo = "unsloth/Qwen3-8B-GGUF";
      rev = "a6adef130ffb23ddaf1a62fec9dced968c9bc482";
      file = "Qwen3-8B-Q4_K_M.gguf";
      hash = "sha256-EgMHulKeskOdbEMNlBBNq9V4SXvHv+fjIrXZkztEm9Q=";
    };
  };
}
