#!/usr/bin/env bash
# Start the backend for omi-local: Parakeet transcription + Threadripper LLM and agent calls.
# Threadripper is an OpenAI-compatible server on LOCAL_LLM_BASE_URL.
#
#   ./scripts/omi-local-up.sh
#   LOCAL_LLM_BASE_URL=http://127.0.0.1:1234/v1 LOCAL_LLM_MODEL=my-model LOCAL_LLM_API_KEY=my-key ./scripts/omi-local-up.sh
set -euo pipefail
cd "$(dirname "$0")/.."
# Permanent storage: keep harness state outside the worktree (worktrees are
# deleted; .local inside one dies with it). Base only; harness appends the
# instance name. Override with OMI_LOCAL_STATE_ROOT.
export OMI_LOCAL_STATE_ROOT="${OMI_LOCAL_STATE_ROOT:-$HOME/.local/share/omi-local}"
# Backend port: 8100 by default, because CUPS takes 8000 on this machine.
export OMI_HARNESS_BACKEND_PORT="${OMI_HARNESS_BACKEND_PORT:-8100}"
# Auth port: 9200, because the homelab auth emulator holds 9099.
export OMI_HARNESS_AUTH_PORT="${OMI_HARNESS_AUTH_PORT:-9200}"
# Typesense: local-stt takes backend+8 (8108), so move typesense off it.
export OMI_HARNESS_TYPESENSE_PORT="${OMI_HARNESS_TYPESENSE_PORT:-8208}"
# Bind and advertise on the Tailscale address so a physical phone can reach
# the services; loopback when Tailscale is absent.
export OMI_DEV_HOST="${OMI_DEV_HOST:-$(tailscale ip -4 2>/dev/null || echo 127.0.0.1)}"
# Presence check only: MODEL_QOS=local routes features to Threadripper.
export OPENAI_API_KEY="${OPENAI_API_KEY:-local}"
export PROVIDER_MODE="${PROVIDER_MODE:-real}"
export OMI_LOCAL_STT="${OMI_LOCAL_STT:-parakeet}"
export MODEL_QOS="${MODEL_QOS:-local}"
export LOCAL_LLM_BASE_URL="${LOCAL_LLM_BASE_URL:-http://threadripper.neon-cirius.ts.net:8080/v1}"
export LOCAL_LLM_MODEL="${LOCAL_LLM_MODEL:-nemochonk-nano-95b-a7b-uncensored-ktq}"
# Reuse the credential from the Pi session that is already connected to Threadripper.
export LOCAL_LLM_API_KEY="${LOCAL_LLM_API_KEY:-$(python3 -c 'import json, os; print(json.load(open(os.path.expanduser("~/.pi/agent/auth.json")))["threadripper"]["key"])')}"
exec make dev-up