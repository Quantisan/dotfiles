#!/usr/bin/env bash
set -euo pipefail

AGY="/opt/homebrew/bin/agy"
JQ="/usr/bin/jq"
MODEL="gemini-4-hydrogen-low"

log() {
        printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$*"
}

wait_for_network() {
        local attempt
        for attempt in $(seq 1 12); do
                if curl -sS --max-time 5 -o /dev/null https://antigravity.google; then
                        return 0
                fi
                sleep 5
        done
        return 1
}

log "Starting agy-auto-renew"

if ! wait_for_network; then
        log "Network unreachable after 60s; aborting" >&2
        exit 1
fi

cd /tmp

exit_code=0
result=$("$AGY" -p "ping" \
        --model "$MODEL" \
        --disable-slash-commands \
        --print-timeout 2m \
        --output-format json) || exit_code=$?

status=""
conv_id=""
err_msg=""
if [ -n "$result" ] && parsed=$("$JQ" -r '[.status // "", .conversation_id // "", .error // ""] | @tsv' <<<"$result" 2>/dev/null); then
        IFS=$'\t' read -r status conv_id err_msg <<<"$parsed"
fi

if [ -n "$conv_id" ]; then
        "$AGY" conversations clean --yes "$conv_id" >/dev/null 2>&1 || true
fi

if [ "$exit_code" -ne 0 ] || [ "$status" != "SUCCESS" ]; then
        log "Ping failed (exit=$exit_code status=${status:-unknown} error=${err_msg:-none})" >&2
        if [ -z "$status" ] && [ -n "$result" ]; then
                log "Raw output: $result" >&2
        fi
        exit 1
fi

log "Ping succeeded (model=$MODEL)"
