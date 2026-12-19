{
  pkgs,
  lib,
  config,
  ...
}:
let
  llamaModels = import ../llama-cpp/models.nix { inherit pkgs lib config; };
  citronModels = import ../citron/models.nix { inherit pkgs lib config; };
  localModels = llamaModels // citronModels;
in
{
  services.litellm = {
    enable = true;
    host = "127.0.0.1";
    port = 4000;

    environment = {
      LITELLM_LOCAL_MODEL_COST_MAP = "true";
      # Loopback-only gateway: local clients share one endpoint without API keys.
      LITELLM_DANGEROUSLY_PERMIT_WEAK_OR_UNSET_MASTER_KEY = "true";
    };

    settings.model_list = lib.mapAttrsToList (name: _: {
      model_name = name;
      litellm_params = {
        model = "openai/${name}";
        api_base = "http://127.0.0.1:9292/v1";
        api_key = "not-needed";
      };
    }) localModels;
  };

  systemd.services.litellm = {
    after = [ "llama-swap.service" ];
    wants = [ "llama-swap.service" ];
  };
}
