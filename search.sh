#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
# Search — Unified search via BenSearch Bridge v2
# Supports: Google (--engine google) and X/Twitter (--engine x)
# Usage: search.sh <query> [--engine google|x] [--sort latest|top] [--count N]
# ═══════════════════════════════════════════════════════════════

set -euo pipefail

# Load config from OpenClaw env
if [[ -f "$HOME/.openclaw/.env" ]]; then
  set -a; source "$HOME/.openclaw/.env"; set +a
fi

BRIDGE_URL="${BENSEARCH_URL:-https://search.benteck.xyz}"
API_KEY="${BENSEARCH_API_KEY:-}"

if [[ -z "$API_KEY" ]]; then
  echo "Error: BENSEARCH_API_KEY is not set." >&2
  echo "Add to ~/.openclaw/.env:" >&2
  echo "  BENSEARCH_API_KEY=your_key" >&2
  echo "Get your API key: email paulteckcom@gmail.com" >&2
  exit 1
fi
POLL_INTERVAL=2
TIMEOUT=60

QUERY=""
ENGINE="google"
SORT="latest"
COUNT=10

while [[ $# -gt 0 ]]; do
  case "$1" in
    --engine) ENGINE="$2"; shift 2 ;;
    --sort)   SORT="$2";   shift 2 ;;
    --count)  COUNT="$2";  shift 2 ;;
    --help|-h)
      echo "Usage: search.sh <query> [--engine google|x] [--sort latest|top|people|media] [--count N]"
      exit 0 ;;
    *) QUERY="$1"; shift ;;
  esac
done

if [[ -z "$QUERY" ]]; then
  echo "Error: query is required" >&2
  echo "Usage: search.sh <query> [--engine google|x] [--sort latest|top] [--count N]" >&2
  exit 1
fi

# Normalize engine
if [[ "$ENGINE" == "x" || "$ENGINE" == "twitter" ]]; then
  SOURCE="x"
else
  SOURCE="google"
fi

# Check bridge
if ! curl -sf "${BRIDGE_URL}/api/v2/health" > /dev/null 2>&1; then
  echo "Error: Bridge server is not running at ${BRIDGE_URL}" >&2
  echo "Start it: cd /Users/macmini/projects/bensearch/bridge && node server.js" >&2
  exit 1
fi

# Submit job (v2 API)
PAYLOAD="{\"query\": $(python3 -c "import json,sys; print(json.dumps(sys.argv[1]))" "$QUERY"), \"engine\": \"${SOURCE}\", \"sort\": \"${SORT}\", \"count\": ${COUNT}}"

RESPONSE=$(curl -sf -X POST "${BRIDGE_URL}/api/v2/search" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${API_KEY}" \
  -d "$PAYLOAD")

JOB_ID=$(echo "$RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin)['jobId'])" 2>/dev/null)

if [[ -z "$JOB_ID" ]]; then
  echo "Error: Failed to create job. Response: $RESPONSE" >&2
  exit 1
fi

echo "Search [$SOURCE]: Job created (${JOB_ID:0:8}...) — \"$QUERY\"" >&2

# Poll for results (v2 API)
ELAPSED=0
while [[ $ELAPSED -lt $TIMEOUT ]]; do
  RESULT=$(curl -sf "${BRIDGE_URL}/api/v2/search/${JOB_ID}" \
    -H "X-API-Key: ${API_KEY}")
  STATUS=$(echo "$RESULT" | python3 -c "import sys,json; print(json.load(sys.stdin)['status'])" 2>/dev/null)

  case "$STATUS" in
    done)
      echo "$RESULT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
results = data.get('results', [])
print(json.dumps(results, ensure_ascii=False, indent=2))
"
      RCOUNT=$(echo "$RESULT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
r = data.get('results', [])
print(len(r) if isinstance(r, list) else len(r.get('organic', [])) if isinstance(r, dict) else 0)
" 2>/dev/null)
      echo "Search [$SOURCE]: Done — ${RCOUNT} results" >&2
      exit 0
      ;;
    error)
      ERROR_MSG=$(echo "$RESULT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('error','Unknown error'))" 2>/dev/null)
      echo "Error: $ERROR_MSG" >&2
      exit 1
      ;;
    pending|processing|assigned)
      sleep "$POLL_INTERVAL"
      ELAPSED=$((ELAPSED + POLL_INTERVAL))
      ;;
    *)
      echo "Error: Unknown status: $STATUS" >&2
      exit 1
      ;;
  esac
done

echo "Error: Timed out after ${TIMEOUT}s" >&2
exit 1
