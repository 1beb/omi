#!/usr/bin/env bash
# Start the backend for omi-local: local Parakeet transcription + local LLM.
# Requires Ollama (or another OpenAI-compatible server) on LOCAL_LLM_BASE_URL.
#
#   ./scripts/omi-local-up.sh
#   LOCAL_LLM_BASE_URL=http://127.0.0.1:1234/v1 LOCAL_LLM_MODEL=my-model ./scripts/omi-local-up.sh
set -euo pipefail
cd "$(dirname "$0")/.."
export PROVIDER_MODE="${PROVIDER_MODE:-real}"
export OMI_LOCAL_STT="${OMI_LOCAL_STT:-parakeet}"
export MODEL_QOS="${MODEL_QOS:-local}"
export LOCAL_LLM_BASE_URL="${LOCAL_LLM_BASE_URL:-http://127.0.0.1:11434/v1}"
export LOCAL_LLM_MODEL="${LOCAL_LLM_MODEL:-llama3.1:8b}"
exec make dev-up