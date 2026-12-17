{ lib }:
let
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  inherit (cmdLib) num;

  # Models declare argument groups (plain values); renderGroup is the only
  # place that knows the llama.cpp flag syntax for them.
  renderGroup = {
    context =
      v:
      [
        "--ctx-size"
        (num v.ctxSize)
      ]
      ++ lib.optionals (v ? kvCache) [
        "--cache-type-k"
        v.kvCache
        "--cache-type-v"
        v.kvCache
      ];

    flashAttention = v: [
      "--flash-attn"
      (if v then "on" else "off")
    ];

    load =
      v:
      lib.optionals (v ? mode) [
        "--load-mode"
        v.mode
      ]
      ++ lib.optionals (v.lazy or false) [
        "--lazy-mode"
        "on"
      ]
      ++ lib.optionals (!(v.mmproj or true)) [ "--no-mmproj" ];

    offload =
      v:
      [
        "--gpu-layers"
        (num v.gpuLayers)
      ]
      ++ lib.optionals (v.cpu or [ ] != [ ]) [
        "-ot"
        (lib.concatMapStringsSep "," (layer: "${layer}=CPU") v.cpu)
      ];

    parallel = v: [
      "--parallel"
      (num v)
    ];

    sampling =
      v:
      lib.concatLists [
        (lib.optionals (v ? temp) [
          "--temp"
          (num v.temp)
        ])
        (lib.optionals (v ? topP) [
          "--top-p"
          (num v.topP)
        ])
        (lib.optionals (v ? topK) [
          "--top-k"
          (num v.topK)
        ])
        (lib.optionals (v ? minP) [
          "--min-p"
          (num v.minP)
        ])
      ];

    speculative = v: [
      "--spec-type"
      v.type
      "--spec-draft-n-max"
      (num v.draftNMax)
    ];
  };

  # Keys accepted inside each group; a typo fails evaluation instead of
  # silently dropping the flag. Scalar groups (flashAttention, parallel) have none.
  groupKeys = {
    context = [
      "ctxSize"
      "kvCache"
    ];
    flashAttention = [ ];
    load = [
      "mode"
      "lazy"
      "mmproj"
    ];
    offload = [
      "gpuLayers"
      "cpu"
    ];
    parallel = [ ];
    sampling = [
      "temp"
      "topP"
      "topK"
      "minP"
    ];
    speculative = [
      "type"
      "draftNMax"
    ];
  };

  argsToFlags =
    args:
    lib.concatMap (
      group:
      if !(builtins.hasAttr group renderGroup) then
        throw "llama-swap: unknown argument group '${group}'"
      else
        let
          value = args.${group};
          unknown = lib.subtractLists groupKeys.${group} (
            builtins.attrNames (if builtins.isAttrs value then value else { })
          );
        in
        if unknown != [ ] then
          throw "llama-swap: unknown key(s) ${lib.concatStringsSep ", " unknown} in argument group '${group}'"
        else
          renderGroup.${group} value
    ) (builtins.attrNames args);
in
{
  inherit argsToFlags;
}
