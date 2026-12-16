{ lib, llama-server }:
let
  # Nix renders floats as "%f" ("1.000000"); llama.cpp logs and the previous
  # config use the short form ("1.0", "0.95"), so trim the padding zeros.
  num =
    v:
    if !builtins.isFloat v then
      toString v
    else
      let
        s = toString v;
        integral = builtins.match "(.*)\\.0+" s;
        trimmed = builtins.match "(.*[1-9])0+" s;
      in
      if integral != null then
        "${builtins.head integral}.0"
      else if trimmed != null then
        builtins.head trimmed
      else
        s;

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
  # Weights come from the store (./llama-gguf.nix). For an ad-hoc model outside
  # the curation, llama-server still accepts --hf-repo/--hf-file (runtime
  # download to /var/cache/llama-swap) as a deliberate exception.
  mkModelCmd =
    {
      model,
      args ? { },
      # One-off flags that are not worth a group; prefer extending renderGroup.
      extraArgs ? [ ],
    }:
    lib.concatStringsSep " " (
      [
        llama-server
        "--model"
        (toString model.main)
      ]
      ++ lib.concatMap (shard: [
        "--shard"
        (toString shard)
      ]) (model.shards or [ ])
      ++ [
        "--host"
        "127.0.0.1"
        "--port"
        "\${PORT}"
        "--no-ui"
      ]
      ++ argsToFlags args
      ++ extraArgs
    );
}
