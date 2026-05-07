#!/bin/bash

MODEL_NAME="$1"
PULL_TIMEOUT=60    # seconds per pull attempt
DELAY=3           # wait between retries

if [ -z "$MODEL_NAME" ]; then
    echo "Usage: $0 <model_name>"
    echo "Example: $0 llama3.2"
    exit 1
fi

echo "Waiting for model '$MODEL_NAME' to be pulled..."

while true; do
    echo "Trying : ollama pull $MODEL_NAME"

    # Run ollama pull in background
    ollama pull "$MODEL_NAME" &
    PULL_PID=$!

    # Start a timer that kills the pull after PULL_TIMEOUT seconds
    (
        sleep "$PULL_TIMEOUT"
        if kill "$PULL_PID" 2>/dev/null; then
            echo >&2 "⏰ Pull of '$MODEL_NAME' killed after $PULL_TIMEOUT seconds."
        fi
    ) &
    TIMER_PID=$!

    # Wait for the pull (or for it to be killed) to finish
    wait "$PULL_PID" 2>/dev/null || true
    kill "$TIMER_PID" 2>/dev/null || true   # in case sleep is still running

    # Check if model now exists in ollama list
    if ollama list | awk 'NR>1 && $1 == "'$MODEL_NAME'" { found=1 } END{ if (found==1) exit 0; exit 1 }'; then
        echo "✅ Model '$MODEL_NAME' is now pulled and available."
        exit 0
    else
        echo "Model not yet pulled. Retrying in $DELAY seconds..."
        sleep "$DELAY"
    fi
done
