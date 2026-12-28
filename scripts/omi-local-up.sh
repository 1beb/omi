#!/usr/bin/env bash
# Start the backend for omi-local: local Parakeet transcription + local LLM.
# Requires Ollama (or another OpenAI-compatible server) on LOCAL_LLM_BASE_URL.
#
#   ./scripts/omi-local-up.sh
#   LOCAL_LLM_BASE_URL=http://127.0.0.1:1234/v1 LOCAL_LLM_MODEL=my-model ./scripts/omi-local-up.sh
set -euo pipefail
cd "$(dirname "$0")/.."
# Permanent storage: keep harness state outside the worktree (worktrees are
# deleted; .local inside one dies with it). Base only; harness appends the
# instance name. Override with OMI_LOCAL_STATE_ROOT.
export OMI_LOCAL_STATE_ROOT="${OMI_LOCAL_STATE_ROOT:-$HOME/.local/share/omi-local}"
export PROVIDER_MODE="${PROVIDER_MODE:-real}"
export OMI_LOCAL_STT="${OMI_LOCAL_STT:-parakeet}"
export MODEL_QOS="${MODEL_QOS:-local}"
export LOCAL_LLM_BASE_URL="${LOCAL_LLM_BASE_URL:-http://127.0.0.1:11434/v1}"
export LOCAL_LLM_MODEL="${LOCAL_LLM_MODEL:-llama3.1:8b}"
exec make dev-up