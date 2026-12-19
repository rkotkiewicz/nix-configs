{ lib, ... }:
let
  modelMeta = import ../model-meta.nix { inherit lib; };

  mkDeployment =
    id: meta:
    let
      modelInfo = {
        max_input_tokens = meta.context;
        supports_function_calling = meta.supports.tools;
        supports_reasoning = meta.supports.reasoning;
        roles = meta.roles;
        quant = meta.quant;
        qualifier = meta.qualifier;
        description = meta.displayName;
      }
      // lib.optionalAttrs (meta ? kvCache) {
        kv_cache = meta.kvCache;
      };
    in
    {
      model_name = id;
      litellm_params = {
        model = "openai/${id}";
        api_base = "http://127.0.0.1:9292/v1";
        api_key = "not-needed";
      };
      model_info = modelInfo;
    };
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

    settings.model_list = lib.mapAttrsToList mkDeployment modelMeta;
  };

  systemd.services.litellm = {
    after = [ "llama-swap.service" ];
    wants = [ "llama-swap.service" ];
  };
}
