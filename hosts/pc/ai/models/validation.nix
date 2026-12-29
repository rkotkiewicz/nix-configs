{ lib }:
let
  knownFields = [
    "name"
    "repo"
    "quant"
    "engine"
    "context"
    "kvCache"
    "speculative"
    "reasoningEffort"
    "supports"
  ];

  requiredFields = [
    "name"
    "repo"
    "quant"
    "engine"
    "context"
  ];

  defaultSupports = {
    tools = false;
    reasoning = false;
  };

  knownSupports = lib.attrNames defaultSupports;

  knownSpeculative = [
    "type"
    "draftNMax"
  ];

  fieldChecks = {
    name = builtins.isString;
    repo = builtins.isString;
    quant = builtins.isString;
    engine =
      v:
      builtins.elem v [
        "llama.cpp"
        "citron"
      ];
    context = v: builtins.isInt v && v > 0;
    kvCache = builtins.isString;
    reasoningEffort = builtins.isString;
    supports =
      v:
      builtins.isAttrs v
      && lib.subtractLists knownSupports (lib.attrNames v) == [ ]
      && lib.all (k: builtins.isBool v.${k}) (lib.attrNames v);
    speculative =
      v:
      builtins.isAttrs v
      && lib.subtractLists knownSpeculative (lib.attrNames v) == [ ]
      && builtins.isString (v.type or null)
      && builtins.isInt (v.draftNMax or null);
  };

  validateProfile =
    index: profile:
    let
      where = "profile #${toString (index + 1)}";
      label =
        if builtins.isAttrs profile && builtins.isString (profile.name or null) then
          " '${profile.name}'"
        else
          "";
    in
    if !builtins.isAttrs profile then
      [ "${where}: expected an attribute set, got ${builtins.typeOf profile}" ]
    else
      let
        prefix = "${where}${label}";
        unknown = lib.subtractLists knownFields (lib.attrNames profile);
        missing = lib.filter (f: !builtins.hasAttr f profile) requiredFields;
        badValues = lib.filter (
          f: builtins.hasAttr f profile && builtins.hasAttr f fieldChecks && !(fieldChecks.${f} profile.${f})
        ) (lib.attrNames fieldChecks);
      in
      lib.optional (unknown != [ ]) "${prefix}: unknown field(s): ${lib.concatStringsSep ", " unknown}"
      ++ lib.optional (
        missing != [ ]
      ) "${prefix}: missing required field(s): ${lib.concatStringsSep ", " missing}"
      ++ map (f: "${prefix}: invalid value for '${f}' (${builtins.typeOf profile.${f}})") badValues;
in
{
  inherit defaultSupports;
  validateProfiles = profiles: lib.concatLists (lib.imap0 validateProfile profiles);
}
