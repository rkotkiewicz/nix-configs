{ lib }:
let
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  inherit (cmdLib) num;

  # Each group owns its accepted keys and flag rendering; scalar groups have no keys.
  groups = {
    context = {
      keys = [
        "ctxSize"
        "kvCache"
      ];
      render =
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
    };

    flashAttention = {
      keys = [ ];
      render = v: [
        "--flash-attn"
        (if v then "on" else "off")
      ];
    };

    load = {
      keys = [
        "mode"
        "lazy"
        "mmproj"
      ];
      render =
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
    };

    offload = {
      keys = [
        "gpuLayers"
        "cpu"
      ];
      render =
        v:
        [
          "--gpu-layers"
          (num v.gpuLayers)
        ]
        ++ lib.optionals (v.cpu or [ ] != [ ]) [
          "-ot"
          (lib.concatMapStringsSep "," (layer: "${layer}=CPU") v.cpu)
        ];
    };

    parallel = {
      keys = [ ];
      render = v: [
        "--parallel"
        (num v)
      ];
    };

    sampling = {
      keys = [
        "temp"
        "topP"
        "topK"
        "minP"
      ];
      render =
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
    };

    speculative = {
      keys = [
        "type"
        "draftNMax"
      ];
      render = v: [
        "--spec-type"
        v.type
        "--spec-draft-n-max"
        (num v.draftNMax)
      ];
    };
  };

  argsToFlags =
    args:
    lib.concatMap (
      group:
      if !(builtins.hasAttr group groups) then
        throw "llama-cpp: unknown argument group '${group}'"
      else
        let
          spec = groups.${group};
          value = args.${group};
          unknown = lib.subtractLists spec.keys (
            builtins.attrNames (if builtins.isAttrs value then value else { })
          );
        in
        if unknown != [ ] then
          throw "llama-cpp: unknown key(s) ${lib.concatStringsSep ", " unknown} in argument group '${group}'"
        else
          spec.render value
    ) (builtins.attrNames args);
in
{
  inherit argsToFlags;
}
