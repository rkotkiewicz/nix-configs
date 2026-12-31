{ pkgs, lib }:
let
  package = import ./package.nix { inherit pkgs lib; };
  weights = import ../weights.nix { inherit pkgs; };
  citronFlags = import ./flags.nix { inherit lib; };
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  citriExe = lib.getExe package;
  modelMeta = import ../models { inherit lib; };

  dflash2Drafter = pkgs.fetchurl {
    url = "https://huggingface.co/gufo-org/Qwen4-35B-A3B-DFlash2-GGUF/resolve/main/Qwen4-35B-A3B-DFlash2-BF16.gguf";
    hash = "sha256-8G7iiS+Pt8cSTrhIfBw2p3OdzkH7KVzG4p8/5JQbfVs=";
  };

  mmproj = pkgs.fetchurl {
    url = "https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF/resolve/38e9fe264223145a2c0b52e77d569da0a1161e9f/mmproj-Qwen4-35B-A3B-BF16.gguf";
    hash = "sha256-k9JtsckF6n/gY1zYX/diLEd7lNxdb74/mSahStEj1po=";
  };

  # Citri locates shard 2 by its numbered name; the HF file is the n-gram table.
  fileRenames = {
    "qwen4:35b:iq3_xxs:citron" = {
      "Qwen4-35B-A3B-ngram-Q8_0.gguf" = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00002-of-00002.gguf";
    };
  };

  models = lib.filterAttrs (_: model: model.engine == "citron") modelMeta;
in
lib.mapAttrs (
  name: meta:
  let
    modelWeights =
      if builtins.hasAttr meta.repo weights && builtins.hasAttr meta.quant weights.${meta.repo} then
        weights.${meta.repo}.${meta.quant}
      else
        throw "citron: no weights for '${meta.repo}' / '${meta.quant}' (model '${name}'); add them to ai/weights.nix";
    renames = fileRenames.${name} or { };
    modelDir = pkgs.runCommand "citri-model-dir-${lib.replaceStrings [ ":" ] [ "-" ] name}" { } ''
      mkdir -p $out
      ${lib.concatMapStringsSep "\n" (
        w:
        let
          outName = renames.${w.name} or w.name;
        in
        "ln -s ${w.src} \"$out/${outName}\""
      ) modelWeights}
      ln -s ${dflash2Drafter} "$out/dflash2.gguf"
      ln -s ${mmproj} "$out/mmproj.gguf"
    '';
    mainFile = builtins.head modelWeights;
    modelFile = renames.${mainFile.name} or mainFile.name;
    args = {
      engine = "Qwen4/RX7900XTX";
      contextSize = meta.context;
      modelId = name;
      draft = "${modelDir}/dflash2.gguf";
      mmproj = "${modelDir}/mmproj.gguf";
    }
    // lib.optionalAttrs (meta ? reasoningEffort) {
      reasoning = meta.reasoningEffort;
    }
    // lib.optionalAttrs (meta ? gpuSessions) {
      gpuSessions = meta.gpuSessions;
    }
    // lib.optionalAttrs (meta ? langfix) {
      langfix = meta.langfix;
    };
  in
  {
    cmd = cmdLib.toCmd [
      [
        citriExe
        "--listen"
        "\${PORT}"
        "--model"
        "${modelDir}/${modelFile}"
        "--draft"
        "${modelDir}/dflash2.gguf"
        "--mmproj"
        "${modelDir}/mmproj.gguf"
      ]
      (citronFlags.argsToFlags args)
    ];
  }
) models
