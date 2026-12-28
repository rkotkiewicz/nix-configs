# Metadata for every local serving profile, shared by model servers and clients.
{ lib }:
let
  profiles = [
    {
      name = "Qwen4:35B";
      repo = "unsloth/Qwen4-35B-A3B-GGUF";
      quant = "UD-IQ4_XS";
      engine = "llama.cpp";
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
      repo = "unsloth/Qwen4-35B-A3B-GGUF";
      quant = "UD-Q3_K_XL";
      engine = "llama.cpp";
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
      repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
      quant = "IQ3_XXS";
      engine = "llama.cpp";
      context = 262144;
      kvCache = "q4_0";
      supports = {
        tools = true;
        reasoning = true;
      };
    }
    {
      name = "Qwen4:35B";
      repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
      quant = "IQ3_XXS";
      engine = "citron";
      context = 262144;
      reasoningEffort = "high";
      supports = {
        tools = true;
        reasoning = true;
      };
    }
    {
      name = "Qwen3.8:27B";
      repo = "unsloth/Qwen3.8-27B-GGUF";
      quant = "UD-Q4_K_XL";
      engine = "llama.cpp";
      context = 196608;
      kvCache = "q4_0";
      supports = {
        tools = true;
        reasoning = true;
      };
    }
    {
      name = "Qwen3:8B";
      repo = "unsloth/Qwen3-8B-GGUF";
      quant = "Q4_K_M";
      engine = "llama.cpp";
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
      engine,
      ...
    }:
    lib.concatStringsSep ":" [
      (lib.toLower name)
      (quantSlug quant)
      (lib.toLower engine)
    ];

  ids = map idFor profiles;

  models = lib.listToAttrs (
    map (profile: {
      name = idFor profile;
      value = profile // {
        displayName = "${profile.name} (${profile.quant}, ${profile.engine})";
      };
    }) profiles
  );
in
assert lib.assertMsg (
  lib.length ids == lib.length (lib.unique ids)
) "model-meta.nix: model IDs must be unique";
models
