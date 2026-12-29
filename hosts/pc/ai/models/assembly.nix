{ lib }:
let
  normalizeProfile =
    defaultSupports: profile:
    profile
    // {
      supports = defaultSupports // (profile.supports or { });
    };

  quantSlug = quant: lib.toLower (lib.replaceStrings [ "-" ] [ "_" ] quant);

  deriveModelId =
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

  deriveDisplayName = profile: "${profile.name} (${profile.quant}, ${profile.engine})";

  findDuplicateIds =
    profiles:
    let
      ids = map deriveModelId profiles;
    in
    lib.filter (id: lib.count (other: other == id) ids > 1) (lib.unique ids);

  buildModel = profile: {
    name = deriveModelId profile;
    value = profile // {
      displayName = deriveDisplayName profile;
    };
  };

  indexModels = profiles: lib.listToAttrs (map buildModel profiles);
in
{
  normalizeProfiles = defaultSupports: profiles: map (normalizeProfile defaultSupports) profiles;
  inherit
    deriveModelId
    deriveDisplayName
    findDuplicateIds
    indexModels
    ;
}
