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

  rawModels = {
    "qwen4-citron" = {
      weights = weights."ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF"."IQ3_XXS";
      # Citron locates shard 2 by its numbered name; the HF file is the n-gram table.
      fileRenames = {
        "Qwen4-35B-A3B-ngram-Q8_0.gguf" = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00002-of-00002.gguf";
      };
      args = {
        contextSize = 262144;
        reasoning = "high";
        modelId = "qwen4-citron";
      };
    };
  };
in
lib.mapAttrs (
  name: def:
  let
    fileRenames = def.fileRenames or { };
    modelDir = pkgs.runCommand "citron-model-dir-${name}" { } ''
      mkdir -p $out
      ${lib.concatMapStringsSep "\n" (
        w:
        let
          outName = fileRenames.${w.name} or w.name;
        in
        "ln -s ${w.src} \"$out/${outName}\""
      ) def.weights}
    '';
    mainFile = builtins.head def.weights;
    modelFile = fileRenames.${mainFile.name} or mainFile.name;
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
      (citronFlags.argsToFlags def.args)
    ];
  }
) rawModels
