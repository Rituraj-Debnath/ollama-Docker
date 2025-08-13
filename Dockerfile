FROM ubuntu:22.04

# 1. Install deps
RUN apt-get update && apt-get install -y \
    python3 \
    python3-venv \
    python3-pip \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 2. Create Python venv & install HF CLI
RUN python3 -m venv hfenv && \
    . hfenv/bin/activate && \
    pip install --upgrade pip && \
    pip install huggingface_hub

# 3. Login & download model (updated for LLaMA 3.1 8B Instruct - Q5_K_M)
RUN . hfenv/bin/activate && \
    huggingface-cli login --token token_123 && \
    huggingface-cli download \
      bartowski/Meta-Llama-3.1-8B-Instruct-GGUF \
      Meta-Llama-3.1-8B-Instruct-Q5_K_M.gguf \
      --local-dir /models \
      --local-dir-use-symlinks False


# 4. Install Ollama
RUN curl -fsSL https://ollama.com/install.sh | sh

# 5. Create Modelfile (updated for LLaMA 3.1 8B Instruct)
RUN echo 'FROM ./Meta-Llama-3.1-8B-Instruct-Q5_K_M.gguf\nSYSTEM "You are LLaMA-3.1-8B-Instruct, a helpful assistant."' > /models/Modelfile

# 6. Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 11434

# 7. Run entrypoint
ENTRYPOINT ["/entrypoint.sh"]