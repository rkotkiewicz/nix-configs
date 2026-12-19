# Metadata for every local serving profile, shared by model servers and clients.
{ lib }:
let
  profiles = [
    {
      name = "Qwen4:35B";
      roles = [ "chat" ];
      repo = "unsloth/Qwen4-35B-A3B-GGUF";
      quant = "UD-IQ4_XS";
      # Qualifier selects the local engine and becomes the last part of the model ID.
      qualifier = "llama.cpp";
      context = 32768;
      kvCache = "q8_0";
      speculative = {
        type = "draft-mtp";
        draftNMax = 2;
      };
      supports = {
        tools = true;
        reasoning = true;
      };
    }

    {
      name = "Qwen4:35B";
      roles = [ ];
      repo = "unsloth/Qwen4-35B-A3B-GGUF";
      quant = "UD-Q3_K_XL";
      qualifier = "llama.cpp";
      context = 262144;
      kvCache = "q4_0";
      speculative = {
        type = "draft-mtp";
        draftNMax = 2;
      };
      supports = {
        tools = true;
        reasoning = true;
      };
    }

    {
      name = "Qwen4:35B";
      roles = [ ];
      repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
      quant = "IQ3_XXS";
      qualifier = "llama.cpp";
      context = 262144;
      kvCache = "q4_0";
      supports = {
        tools = true;
        reasoning = true;
      };
    }

    {
      name = "Qwen4:35B";
      roles = [ "thinking" ];
      repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
      quant = "IQ3_XXS";
      qualifier = "citron";
      context = 262144;
      reasoningEffort = "high";
      supports = {
        tools = true;
        reasoning = true;
      };
    }

    {
      name = "Qwen3.8:27B";
      roles = [ "coding" ];
      repo = "unsloth/Qwen3.8-27B-GGUF";
      quant = "UD-Q4_K_XL";
      qualifier = "llama.cpp";
      context = 196608;
      kvCache = "q4_0";
      supports = {
        tools = true;
        reasoning = true;
      };
    }

    {
      name = "Qwen3:8B";
      roles = [ "small" ];
      repo = "unsloth/Qwen3-8B-GGUF";
      quant = "Q4_K_M";
      qualifier = "llama.cpp";
      context = 32768;
      supports = {
        tools = true;
        reasoning = true;
      };
    }
  ];

  quantSlug = quant: lib.toLower (lib.replaceStrings [ "-" ] [ "_" ] quant);

  idFor =
    {
      name,
      quant,
      qualifier,
      ...
    }:
    lib.concatStringsSep ":" [
      (lib.toLower name)
      (quantSlug quant)
      (lib.toLower qualifier)
    ];

  displayName =
    {
      name,
      roles,
      quant,
      qualifier,
      ...
    }:
    "${name} (${
      lib.concatStringsSep ", " (
        roles
        ++ [
          quant
          qualifier
        ]
      )
    })";

  ids = map idFor profiles;

  models = lib.listToAttrs (
    map (profile: {
      name = idFor profile;
      value = profile // {
        displayName = displayName profile;
      };
    }) profiles
  );
in
assert lib.assertMsg (
  lib.length ids == lib.length (lib.unique ids)
) "model-meta.nix: model IDs must be unique";
models
