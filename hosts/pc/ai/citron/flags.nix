{ lib }:
let
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  inherit (cmdLib) num;

  renderGroup = {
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
  };

  argsToFlags =
    args:
    lib.concatMap (
      group:
      if !(builtins.hasAttr group renderGroup) then
        throw "citron: unknown argument group '${group}'"
      else
        renderGroup.${group} args.${group}
    ) (builtins.attrNames args);
in
{
  inherit argsToFlags;
}
