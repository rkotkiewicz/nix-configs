{
  pkgs,
  lib,
  config,
}:
let
  weights = import ../weights.nix { inherit pkgs; };
  citronFlags = import ./flags.nix { inherit lib; };
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  citronPkg = import ./default.nix { inherit pkgs lib config; };
  citronExe = lib.getExe citronPkg;
  modelMeta = import ../model-meta.nix { inherit lib; };

  # Citron locates shard 2 by its numbered name; the HF file is the n-gram table.
  fileRenames = {
    "qwen4:35b:iq3_xxs:citron" = {
      "Qwen4-35B-A3B-ngram-Q8_0.gguf" = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00002-of-00002.gguf";
    };
  };

  models = lib.filterAttrs (_: model: model.qualifier == "citron") modelMeta;
in
lib.mapAttrs (
  name: meta:
  let
    modelWeights = weights.${meta.repo}.${meta.quant};
    renames = fileRenames.${name} or { };
    modelDir = pkgs.runCommand "citron-model-dir-${lib.replaceStrings [ ":" ] [ "-" ] name}" { } ''
      mkdir -p $out
      ${lib.concatMapStringsSep "\n" (
        w:
        let
          outName = renames.${w.name} or w.name;
        in
        "ln -s ${w.src} \"$out/${outName}\""
      ) modelWeights}
    '';
    mainFile = builtins.head modelWeights;
    modelFile = renames.${mainFile.name} or mainFile.name;
    args = {
      contextSize = meta.context;
      modelId = name;
    }
    // lib.optionalAttrs (meta ? reasoningEffort) {
      reasoning = meta.reasoningEffort;
    };
  in
  {
    cmd = cmdLib.toCmd [
      [
        citronExe
        "--listen"
        "\${PORT}"
        "--model"
        "${modelDir}/${modelFile}"
      ]
      (citronFlags.argsToFlags args)
    ];
  }
) models
