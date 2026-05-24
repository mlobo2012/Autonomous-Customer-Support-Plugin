#!/usr/bin/env bash
set -euo pipefail

# Identity gate for autonomous customer support.
#
# This PreToolUse hook blocks account/billing WRITE actions unless the Case
# Record proves the requester has verified identity evidence. Tool-name matching
# is vendor-neutral and configurable with CS_IDENTITY_GATE_PATTERNS, a
# comma-separated list of extended regular expressions matched against
# hook input field `tool_name`. The Case Record path is read from
# CS_CASE_RECORD_PATH or from hook JSON fields such as
# tool_input.case_record_path / tool_input.caseRecordPath. The gate fails closed
# on malformed hook input, missing Case Record, unverified identity, expired
# verification, missing target account, or account mismatch.

DEFAULT_PATTERNS='mcp__billing__.*,mcp__identity__.*,mcp__.*__(issue_refund|create_credit|change_plan|reset_credential|update_account|update_billing|write_account).*,.*(billing|account|identity).*(write|update|issue|refund|credit|change|reset).*'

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

payload="$(cat)"

if ! printf '%s' "$payload" | jq empty >/dev/null 2>&1; then
  deny "identity-gate blocked: malformed PreToolUse JSON, so account/billing write intent is ambiguous."
  exit 0
fi

tool_name="$(printf '%s' "$payload" | jq -r '.tool_name // empty')"
if [[ -z "$tool_name" ]]; then
  deny "identity-gate blocked: missing tool_name in PreToolUse JSON."
  exit 0
fi

patterns="${CS_IDENTITY_GATE_PATTERNS:-$DEFAULT_PATTERNS}"
match_status=0
if tool_matches "$tool_name" "$patterns"; then
  match_status=0
else
  match_status=$?
fi

if [[ "$match_status" -eq 2 ]]; then
  deny "identity-gate blocked: CS_IDENTITY_GATE_PATTERNS contains an invalid regular expression."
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
  deny "identity-gate blocked: protected account/billing write has no Case Record path."
  exit 0
fi

if [[ ! -r "$case_record_path" ]]; then
  deny "identity-gate blocked: Case Record is missing or unreadable."
  exit 0
fi

if ! jq empty "$case_record_path" >/dev/null 2>&1; then
  deny "identity-gate blocked: Case Record is not valid JSON."
  exit 0
fi

target_account="$(printf '%s' "$payload" | jq -r '
  .tool_input.target_account //
  .tool_input.targetAccount //
  .tool_input.account_id //
  .tool_input.accountId //
  .tool_input.customer.accountId //
  .tool_input.billingCustomer.accountId //
  empty
')"

if [[ -z "$target_account" ]]; then
  deny "identity-gate blocked: protected write has no explicit target account."
  exit 0
fi

now_epoch="$(date -u +%s)"

if ! jq -e --argjson now "$now_epoch" '
  (.identityVerification // {}) as $identity
  | ($identity.status == "verified")
  and (($identity.evidence // []) | length > 0)
  and (
    (($identity.expiresAt // "") == "")
    or (($identity.expiresAt | fromdateiso8601) > $now)
  )
' "$case_record_path" >/dev/null 2>&1; then
  deny "identity-gate blocked: Case Record identityVerification is missing, unverified, expired, or lacks evidence."
  exit 0
fi

case_account="$(jq -r '.identityVerification.verifiedAccountId // .customer.accountId // empty' "$case_record_path")"
if [[ -z "$case_account" || "$target_account" != "$case_account" ]]; then
  deny "identity-gate blocked: protected write target account does not match the verified Case Record account."
  exit 0
fi

exit 0
