{ pkgs, ... }:
{
  services.karakeep = {
    enable = true;
    browser.enable = true;

    extraEnvironment = {
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      INFERENCE_TEXT_MODEL = "gemma4:12b";
      INFERENCE_IMAGE_MODEL = "gemma4:12b";
      INFERENCE_CONTEXT_LENGTH = "32768";
      INFERENCE_ENABLE_AUTO_SUMMARIZATION = "true";
      INFERENCE_ENABLE_AUTO_TAGGING = "true";
    };
  };
}
