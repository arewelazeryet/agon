#!/usr/bin/env bash
# Fetch one ranking variant from agon, then report the outcome to Discord.
# Usage: ./fetch.sh <osu|taiko|catch|maniaall|mania4k|mania7k>
#
# Env:
#   AGON_URL            Base URL of the agon server (default: http://localhost:6727)
#   DISCORD_WEBHOOK_URL Discord webhook URL to notify (required)
set -euo pipefail

VARIANT="${1:-}"
AGON_URL="${AGON_URL:-http://localhost:6727}"
WEBHOOK_URL="${DISCORD_WEBHOOK_URL:?DISCORD_WEBHOOK_URL must be set}"

case "$VARIANT" in
  osu|taiko|catch|maniaall|mania4k|mania7k) ;;
  *) echo "Usage: $0 <osu|taiko|catch|maniaall|mania4k|mania7k>" >&2; exit 2 ;;
esac

notify() { # $1 = message text
  local escaped
  escaped=$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e ':a;N;$!ba;s/\n/\\n/g')
  curl -sS -X POST -H 'Content-Type: application/json' \
    -d "{\"content\":\"$escaped\"}" "$WEBHOOK_URL" > /dev/null
}

output=$(curl -sS -w '\n%{http_code}' "$AGON_URL/?variant=$VARIANT") || {
  notify "❌ agon: request failed for \`$VARIANT\` (could not reach $AGON_URL)"
  exit 1
}

http_code=$(printf '%s' "$output" | tail -n 1)
body=$(printf '%s' "$output" | sed '$d')

if [ "$http_code" = "200" ]; then
  stored=$(printf '%s' "$body" | grep -o '"stored":[0-9]*' | grep -o '[0-9]*' || true)
  notify "✅ agon: stored ${stored:-?} rows for \`$VARIANT\`"
else
  notify "❌ agon: fetch failed for \`$VARIANT\` (HTTP $http_code): $body"
  exit 1
fi
