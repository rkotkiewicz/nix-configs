{ lib }:
let
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  inherit (cmdLib) num;

  renderGroup = {
    engine = v: [
      "--engine"
      v
    ];

    contextSize = v: [
      "--context-size"
      (num v)
    ];

    reasoning = v: [
      "--reasoning"
      v
    ];

    modelId = v: [
      "--model-id"
      v
    ];

    draft = v: [
      "--draft"
      v
    ];

    mmproj = v: [
      "--mmproj"
      v
    ];

    gpuSessions = v: [
      "--gpu-sessions"
      (num v)
    ];

    langfix = v: lib.optional v "--enable-langfix";
  };

  argsToFlags =
    args:
    lib.concatMap (
      group:
      if !(builtins.hasAttr group renderGroup) then
        throw "citri: unknown argument group '${group}'"
      else
        renderGroup.${group} args.${group}
    ) (builtins.attrNames args);
in
{
  inherit argsToFlags;
}
