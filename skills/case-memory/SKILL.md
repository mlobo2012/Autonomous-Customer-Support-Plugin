---
name: case-memory
description: Durable Case Record contract for autonomous support state, cross-turn memory, audit log, lane kill-switches, pending replies, citations, action plans, and escalation packets.
---

# /case-memory

The Case Record is the durable, externalised state contract for this autonomous support plugin. It prevents context loss by keeping every lane's state outside the chat transcript.

## Schema

The authoritative JSON Schema is:

`schemas/case-record.schema.json`

Account and billing actions reference structured plans validated by:

`schemas/action-plan.schema.json`

## Lifecycle

1. `intake-watcher` creates the Case Record for a new `~~support platform` ticket or `~~email` thread.
2. `triage-agent` writes `classification`, duplicates, known issue refs, priority, owner, and lane.
3. `router` updates lane assignment and honors `laneStates`.
4. `researcher` writes `researchBrief` and source index.
5. `composer` writes `pendingReply` and claim inventory.
6. Verifiers write gate results to `pendingReply.verification`, `actionPlanRef.authorization`, or `escalationPacket.coordinatorGate`.
7. `sender`, `action-agent`, `tracker-agent`, and `kb-author` record external writes and references.
8. `follow-up-agent` and `drift-monitor` update metrics, stale status, quality reports, and reopen signals.
9. All agents append to `auditLog`; prior audit entries are never mutated or removed.

## Required Record Areas

- **Ticket:** external ticket id, source, URL, status, timestamps.
- **Customer:** account id, contact id, email, plan, ARR at risk, CRM ref.
- **Identity verification:** status, method, verified account/contact ids, evidence, expiration.
- **Classification:** category, P1-P4 priority, product area, owner, lane, known issues, duplicates.
- **Research brief:** answer, confidence, findings, source index, gaps.
- **Pending reply:** channel, body, language, per-claim citations, verification results, sent state.
- **Action plan reference:** pointer to a structured Action Plan and authorization gate result.
- **Escalation packet:** severity, target team, impact, repro steps, tracker/chat refs, coordinator gate.
- **KB work:** article id/url, dedupe result, source case ids.
- **Lane states:** mode, kill-switch, reason, updated timestamp and actor.
- **Metrics:** latency, groundedness, reopen count, CSAT and cluster-level signals.
- **Audit log:** append-only event history.

## Agent Rules

- Read from the Case Record before acting.
- Write structured state back after acting.
- Use append-only audit entries.
- Do not treat conversation transcript as the source of truth.
- Do not clear kill-switch flags without an explicit audited operator action.
- Do not send externally unless the relevant Case Record gate status passes and the hook allows the tool call.

## Case Record Path

Hard gate hooks read the Case Record path from `CS_CASE_RECORD_PATH` or the hook input JSON fields `tool_input.case_record_path`, `tool_input.caseRecordPath`, `tool_input.caseRecord.path`, `case_record_path`, or `caseRecordPath`.
