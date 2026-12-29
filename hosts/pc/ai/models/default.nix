{ lib }:
let
  profiles = import ./profiles.nix;
  validation = import ./validation.nix { inherit lib; };
  assembly = import ./assembly.nix { inherit lib; };

  validationErrors = validation.validateProfiles profiles;
  normalizedProfiles = assembly.normalizeProfiles validation.defaultSupports profiles;
  duplicateIds = assembly.findDuplicateIds normalizedProfiles;

  throwProfileErrors =
    errors: throw "model profiles invalid:\n  - ${lib.concatStringsSep "\n  - " errors}";
in
if validationErrors != [ ] then
  throwProfileErrors validationErrors
else if duplicateIds != [ ] then
  throwProfileErrors (map (id: "duplicate model ID: ${id}") duplicateIds)
else
  assembly.indexModels normalizedProfiles
