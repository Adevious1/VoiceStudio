#!/usr/bin/env bash
# Launch VoiceStudio from source with this fork's safeguards on.
#
#   scripts/run-local.sh           desktop app (Electron)
#   scripts/run-local.sh --api     backend only, on 127.0.0.1:3900
#
# Safeguards:
#   - No product analytics, crash reports, or Hugging Face telemetry.
#   - Backend listens on 127.0.0.1 only, and LAN sharing is refused.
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
export OMNIVOICE_DISABLE_NETWORK_SHARE=1
export VITE_PREVIEW_OFFLINE=1
export VOICESTUDIO_DISABLE_UPDATER=1
# Set (not unset) so a .env file or ~/.config/omnivoice/env can't turn them on.
export OMNIVOICE_ALLOW_REMOTE_CODE=0
export VOICESTUDIO_ALLOW_LOCAL_AGENTS=0

# The app attaches to a backend already listening on its port, which would
# skip every backend safeguard above. Start our own or stop.
# Exported so a .env file (which bun loads) cannot point the app at another port.
port="${OMNIVOICE_PORT:-3900}"
port="${port//[[:space:]]/}"
# Strip leading zeros and cap at five digits before any arithmetic, so a huge
# value can't wrap around to a valid port.
[[ "$port" =~ ^0+([0-9]+)$ ]] && port="${BASH_REMATCH[1]}"
if ! [[ "$port" =~ ^[0-9]{1,5}$ ]] || (( 10#$port < 1 || 10#$port > 65535 )); then
  echo "run-local: OMNIVOICE_PORT must be a port number (1-65535)." >&2
  exit 1
fi
port=$((10#$port))
export OMNIVOICE_PORT="$port"
if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
  echo "run-local: port $port is already in use. Quit the other VoiceStudio backend first." >&2
  exit 1
fi

if [[ "${VOICESTUDIO_OFFLINE:-}" == "1" ]]; then
  export HF_HUB_OFFLINE=1
fi

if [[ "${1:-}" == "--api" ]]; then
  exec bun run dev:api
fi
exec bun run dev
