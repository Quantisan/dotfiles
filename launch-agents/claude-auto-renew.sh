#!/usr/bin/env bash
set -euo pipefail

CLAUDE="$HOME/.local/bin/claude"
JQ="/usr/bin/jq"
MODEL="haiku"

log() {
	printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$*"
}

wait_for_network() {
	local attempt
	for attempt in $(seq 1 12); do
		if curl -sS --max-time 5 -o /dev/null https://api.anthropic.com; then
			return 0
		fi
		sleep 5
	done
	return 1
}

log "Starting claude-auto-renew"

if ! wait_for_network; then
	log "Network unreachable after 60s; aborting" >&2
	exit 1
fi

cd /tmp

exit_code=0
result=$("$CLAUDE" -p "ping" \
	--model "$MODEL" \
	--max-turns 1 \
	--tools "" \
	--disable-slash-commands \
	--strict-mcp-config \
	--no-session-persistence \
	--output-format json) || exit_code=$?

is_error=""
subtype=""
if [ -n "$result" ] && parsed=$("$JQ" -r '[(.is_error | tostring), .subtype // ""] | @tsv' <<<"$result" 2>/dev/null); then
	IFS=$'\t' read -r is_error subtype <<<"$parsed"
fi

if [ "$exit_code" -ne 0 ] || [ "$is_error" != "false" ] || [ "$subtype" != "success" ]; then
	log "Ping failed (exit=$exit_code is_error=${is_error:-unknown} subtype=${subtype:-unknown})" >&2
	if [ -n "$result" ]; then
		log "Raw output: $result" >&2
	fi
	exit 1
fi

log "Ping succeeded (model=$MODEL)"
