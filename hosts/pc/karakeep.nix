{ pkgs, ... }:
{
  services.karakeep = {
    enable = true;
    browser.enable = true;

    extraEnvironment = {
      # llama-swap speaks the OpenAI protocol, not Ollama's
      OPENAI_BASE_URL = "http://127.0.0.1:9292/v1";
      # Karakeep requires some key to enable inference; llama-swap has no auth
      OPENAI_API_KEY = "llama-swap";
      INFERENCE_TEXT_MODEL = "qwen3-8b";
      INFERENCE_CONTEXT_LENGTH = "32768";
      INFERENCE_ENABLE_AUTO_SUMMARIZATION = "true";
      INFERENCE_ENABLE_AUTO_TAGGING = "true";
      # the first request downloads and loads the model, exceeding the 30 s default
      INFERENCE_JOB_TIMEOUT_SEC = "600";
    };
  };
}
