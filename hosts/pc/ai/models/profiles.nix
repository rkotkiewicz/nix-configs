[
  {
    name = "Qwen4:35B";
    repo = "unsloth/Qwen4-35B-A3B-GGUF";
    quant = "UD-IQ4_XS";
    engine = "llama.cpp";
    context = 65536;
    kvCache = "q4_0";
    speculative = {
      type = "draft-mtp";
      draftNMax = 3;
    };
    sampling = {
      temp = 1.0;
      topP = 0.95;
      topK = 20;
      minP = 0.0;
    };
    supports = {
      tools = true;
      reasoning = true;
    };
  }
  {
    name = "Qwen4:35B";
    repo = "unsloth/Qwen4-35B-A3B-GGUF";
    quant = "UD-Q3_K_XL";
    engine = "llama.cpp";
    context = 262144;
    kvCache = "q4_0";
    speculative = {
      type = "draft-mtp";
      draftNMax = 3;
    };
    sampling = {
      temp = 1.0;
      topP = 0.95;
      topK = 20;
      minP = 0.0;
    };
    supports = {
      tools = true;
      reasoning = true;
    };
  }
  {
    name = "Qwen4:35B";
    repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
    quant = "IQ3_XXS";
    engine = "llama.cpp";
    context = 262144;
    kvCache = "q4_0";
    sampling = {
      temp = 1.0;
      topP = 0.95;
      topK = 20;
      minP = 0.0;
    };
    supports = {
      tools = true;
      reasoning = true;
    };
  }
  {
    name = "Qwen4:35B";
    repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
    quant = "IQ3_XXS";
    engine = "citron";
    context = 262144;
    reasoningEffort = "high";
    gpuSessions = 1;
    langfix = true;
    supports = {
      tools = true;
      reasoning = true;
    };
  }
  {
    name = "Qwen3.8:27B";
    repo = "unsloth/Qwen3.8-27B-GGUF";
    quant = "UD-Q4_K_XL";
    engine = "llama.cpp";
    context = 262144;
    kvCache = "q4_0";
    sampling = {
      temp = 1.0;
      topP = 0.95;
      topK = 20;
      minP = 0.0;
    };
    supports = {
      tools = true;
      reasoning = true;
    };
  }
  {
    name = "Qwen3:8B";
    repo = "unsloth/Qwen3-8B-GGUF";
    quant = "Q4_K_M";
    engine = "llama.cpp";
    context = 32768;
    sampling = {
      temp = 0.6;
      topP = 0.95;
      topK = 20;
      minP = 0.0;
    };
    supports = {
      tools = true;
      reasoning = true;
    };
  }
]
