{ ... }:
{
  services.karakeep = {
    enable = true;
    browser.enable = true;

    extraEnvironment = {
      # LiteLLM exposes one OpenAI-compatible gateway for local models
      OPENAI_BASE_URL = "http://127.0.0.1:4000/v1";
      # Karakeep requires some key to enable inference; LiteLLM has no auth on loopback
      OPENAI_API_KEY = "not-needed";
      INFERENCE_TEXT_MODEL = "qwen3:8b:q4_k_m:llama.cpp";
      INFERENCE_CONTEXT_LENGTH = "32768";
      INFERENCE_ENABLE_AUTO_SUMMARIZATION = "true";
      INFERENCE_ENABLE_AUTO_TAGGING = "true";
      # the first request downloads and loads the model, exceeding the 30 s default
      INFERENCE_JOB_TIMEOUT_SEC = "600";
    };
  };
}
