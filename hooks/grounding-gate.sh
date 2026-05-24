#!/usr/bin/env bash
set -euo pipefail

# Grounding gate for autonomous customer support.
#
# This PreToolUse hook blocks customer SEND actions unless the Case Record's
# pendingReply contains a claim inventory and every customer-facing factual or
# policy claim has at least one source citation reviewed within the last 90
# days. Tool-name matching is vendor-neutral and configurable with
# CS_GROUNDING_GATE_PATTERNS, a comma-separated list of extended regular
# expressions matched against hook input field `tool_name`. The Case Record path
# is read from CS_CASE_RECORD_PATH or from hook JSON fields such as
# tool_input.case_record_path / tool_input.caseRecordPath. The gate fails closed
# on malformed hook input, missing Case Record, missing pending reply, or stale /
# absent citations.

DEFAULT_PATTERNS='mcp__.*__(send_email|send.*email|reply.*ticket|post.*reply|create.*reply|send_customer.*|update_customer.*).*,.*(support|email|customer).*(send|reply|post).*'

deny() {
  local reason="$1"
  jq -n --arg reason "$reason" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
}

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

tool_matches() {
  local tool_name="$1"
  local patterns_raw="$2"
  local pattern status
  local -a patterns

  IFS=',' read -r -a patterns <<< "$patterns_raw"
  for pattern in "${patterns[@]}"; do
    pattern="$(trim "$pattern")"
    [[ -z "$pattern" ]] && continue

    if printf '%s\n' "$tool_name" | grep -Eiq -- "$pattern"; then
      return 0
    fi
    status=$?
    if [[ "$status" -gt 1 ]]; then
      return 2
    fi
  done

  return 1
}

cutoff_epoch() {
  if date -u -d '90 days ago' +%s >/dev/null 2>&1; then
    date -u -d '90 days ago' +%s
  else
    date -u -v-90d +%s
  fi
}

payload="$(cat)"

if ! printf '%s' "$payload" | jq empty >/dev/null 2>&1; then
  deny "grounding-gate blocked: malformed PreToolUse JSON, so customer-send intent is ambiguous."
  exit 0
fi

tool_name="$(printf '%s' "$payload" | jq -r '.tool_name // empty')"
if [[ -z "$tool_name" ]]; then
  deny "grounding-gate blocked: missing tool_name in PreToolUse JSON."
  exit 0
fi

patterns="${CS_GROUNDING_GATE_PATTERNS:-$DEFAULT_PATTERNS}"
match_status=0
if tool_matches "$tool_name" "$patterns"; then
  match_status=0
else
  match_status=$?
fi

if [[ "$match_status" -eq 2 ]]; then
  deny "grounding-gate blocked: CS_GROUNDING_GATE_PATTERNS contains an invalid regular expression."
  exit 0
fi

if [[ "$match_status" -ne 0 ]]; then
  exit 0
fi

case_record_path="${CS_CASE_RECORD_PATH:-}"
if [[ -z "$case_record_path" ]]; then
  case_record_path="$(printf '%s' "$payload" | jq -r '
    .tool_input.case_record_path //
    .tool_input.caseRecordPath //
    .tool_input.caseRecord.path //
    .case_record_path //
    .caseRecordPath //
    empty
  ')"
fi

if [[ -z "$case_record_path" ]]; then
  deny "grounding-gate blocked: customer send has no Case Record path."
  exit 0
fi

if [[ ! -r "$case_record_path" ]]; then
  deny "grounding-gate blocked: Case Record is missing or unreadable."
  exit 0
fi

if ! jq empty "$case_record_path" >/dev/null 2>&1; then
  deny "grounding-gate blocked: Case Record is not valid JSON."
  exit 0
fi

cutoff="$(cutoff_epoch)"

if ! jq -e --argjson cutoff "$cutoff" '
  (.pendingReply // null) as $reply
  | $reply != null
  and (($reply.body // "") | length > 0)
  and (($reply.claims // []) | length > 0)
  and (
    [
      ($reply.claims // [])[]
      | select((.customerFacing // true) == true)
      | select(.claimType == "factual" or .claimType == "policy")
      | select(
          ((.citations // [])
            | map(
                select(
                  ((.sourceId // "") | length > 0)
                  and ((.lastReviewedAt // "") | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}$"))
                  and (((.lastReviewedAt + "T00:00:00Z") | fromdateiso8601) >= $cutoff)
                )
              )
            | length
          ) == 0
        )
    ] | length == 0
  )
' "$case_record_path" >/dev/null 2>&1; then
  deny "grounding-gate blocked: pendingReply has missing, stale, or absent citations for customer-facing factual/policy claims."
  exit 0
fi

exit 0
