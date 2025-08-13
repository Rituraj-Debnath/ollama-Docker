#!/bin/bash
set -e

# Start Ollama server in the background
ollama serve &

# Wait until the server is responding
echo "Waiting for Ollama server to start..."
until curl -s http://127.0.0.1:11434/api/version >/dev/null; do
  sleep 1
done

if ! ollama list | grep -q "llama-3.1-8b-instruct-q5"; then
  echo "Creating model llama-3.1-8b-instruct-q5..."
  ollama create llama-3.1-8b-instruct-q5 -f /models/Modelfile
else
  echo "Model already exists, skipping creation."
fi


# Keep the container running in foreground
tail -f /dev/null