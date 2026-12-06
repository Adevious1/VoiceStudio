#!/usr/bin/env bash
# Launch VoiceStudio from source with this fork's safeguards on.
#
#   scripts/run-local.sh           desktop app (Electron)
#   scripts/run-local.sh --api     backend only, on 127.0.0.1:3900
#
# Safeguards:
#   - No product analytics, crash reports, or Hugging Face telemetry.
#   - Backend listens on 127.0.0.1 only; LAN exposure is refused.
#   - No GitHub star-count polling and no auto-updater.
#   - MOSS-TTS engines (trust_remote_code) stay blocked.
#   - The in-app repair/translation agents cannot launch local coding CLIs.
#   - Runs from source, so the curl|sh installer, Gatekeeper stripping and
#     shell rc edits never happen.
# Set VOICESTUDIO_OFFLINE=1 to also block Hugging Face downloads once your
# models are installed.
set -euo pipefail

cd "$(dirname "$0")/.."

export OMNIVOICE_ANALYTICS_DISABLED=1
export SUPERMETRY_SITE_ID=""
export HF_HUB_DISABLE_TELEMETRY=1
export DO_NOT_TRACK=1
export OMNIVOICE_BIND_HOST=127.0.0.1
export VITE_PREVIEW_OFFLINE=1
export VOICESTUDIO_DISABLE_UPDATER=1
unset OMNIVOICE_ALLOW_REMOTE_CODE VOICESTUDIO_ALLOW_LOCAL_AGENTS OMNIVOICE_MCP_BASE_PATH

if [[ "${VOICESTUDIO_OFFLINE:-}" == "1" ]]; then
  export HF_HUB_OFFLINE=1
fi

if [[ "${1:-}" == "--api" ]]; then
  exec bun run dev:api
fi
exec bun run dev
