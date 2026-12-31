# Curated GGUF weights pinned in the Nix store (store-first policy).
{ pkgs }:
let
  lib = pkgs.lib;

  fetchGguf =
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

  # Identical LFS blob shared by the two Qwen4 quants (~10.7 GiB).
  qwen4Engram = {
    file = "UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf";
    hash = "sha256-QZuThW55pvIzgWDZjTtrdQQsV3hq+SwwEEBbe4CNxLQ=";
  };

  sources = {
    "unsloth/Qwen4-35B-A3B-GGUF" = {
      rev = "3260a77d6f04ad2a5b227b1915b6a1d148140fad";
      variants = {
        "UD-IQ4_XS" = [
          {
            file = "UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf";
            hash = "sha256-msHW0gdlavRXVx96zQaJbwrxpxxAzRTqHJnSwdK9GDI=";
          }
          qwen4Engram
        ];
        "UD-Q3_K_XL" = [
          {
            file = "UD-Q3_K_XL/Qwen4-35B-A3B-UD-Q3_K_XL-00001-of-00002.gguf";
            hash = "sha256-j3Tw1andqRTF3CBGJJAC1SnNu4QVVVlRSSF3nWi2GBA=";
          }
          qwen4Engram
        ];
      };
    };

    "unsloth/Qwen3.8-27B-GGUF" = {
      rev = "4af51b3542f775b0a8e4b310bfb3f17e01c306c9";
      variants."UD-Q4_K_XL" = [
        {
          file = "Qwen3.8-27B-UD-Q4_K_XL.gguf";
          hash = "sha256-Kl81ZfOc+IUQPaWRGCwSZtpkdFc3tCtFL9PmdTafEhE=";
        }
      ];
    };

    "unsloth/Qwen3-8B-GGUF" = {
      rev = "a6adef130ffb23ddaf1a62fec9dced968c9bc482";
      variants."Q4_K_M" = [
        {
          file = "Qwen3-8B-Q4_K_M.gguf";
          hash = "sha256-EgMHulKeskOdbEMNlBBNq9V4SXvHv+fjIrXZkztEm9Q=";
        }
      ];
    };

    "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" = {
      rev = "38e9fe264223145a2c0b52e77d569da0a1161e9f";
      variants."IQ3_XXS" = [
        {
          file = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
          hash = "sha256-bJ7dXueRPyO7VxYECLD5x6z52SNUuE3KunvbwKDlsDM=";
        }
        {
          file = "ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf";
          hash = "sha256-U3+scz3TAyAtTRPlF/0n6wcmtOZFKkWuZUD6XbBnug4=";
        }
      ];
    };
  };
in
{
  models = lib.mapAttrs (
    repo:
    { rev, variants }:
    lib.mapAttrs (
      _variant: files:
      map (f: {
        name = builtins.baseNameOf f.file;
        src = fetchGguf {
          inherit repo rev;
          inherit (f) file hash;
        };
      }) files
    ) variants
  ) sources;

  auxiliary = {
    dflash2 = fetchGguf {
      repo = "gufo-org/Qwen4-35B-A3B-DFlash2-GGUF";
      rev = "main";
      file = "Qwen4-35B-A3B-DFlash2-BF16.gguf";
      hash = "sha256-8G7iiS+Pt8cSTrhIfBw2p3OdzkH7KVzG4p8/5JQbfVs=";
    };
    mmproj = fetchGguf {
      repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
      rev = "38e9fe264223145a2c0b52e77d569da0a1161e9f";
      file = "mmproj-Qwen4-35B-A3B-BF16.gguf";
      hash = "sha256-k9JtsckF6n/gY1zYX/diLEd7lNxdb74/mSahStEj1po=";
    };
  };
}
