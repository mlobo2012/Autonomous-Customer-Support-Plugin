---
name: autonomous-support-loop
description: Master orchestrator for the autonomous customer-support loop across intake, triage, grounded answer, identity-gated actions, escalation, and KB self-healing.
argument-hint: "<case record id, ticket id, or lane heartbeat>"
---

# /autonomous-support-loop

> If you see unfamiliar placeholders or need to check which tools are connected, see [CONNECTORS.md](../../CONNECTORS.md).

This is the front-door operating loop for the autonomous customer-support plugin. It coordinates named agents through the durable Case Record and degrades lanes independently through kill-switches.

## Honest Operating Note

This plugin supplies the autonomous architecture, agent contracts, Case Record, schemas, and enforcement gates. Unattended running requires pairing it with a scheduler or background runner such as OpenClaw cron, Cowork background jobs, or a long-running harness. The scheduler supplies the heartbeat; this plugin supplies the lane choreography and safety gates.

## End-to-End Flow

```
intake-watcher
  -> case-memory-service
  -> triage-agent
  -> router
     -> answer lane:
        researcher -> composer -> grounding-verifier -> tone-verifier
        -> multilingual-safety-verifier when needed -> sender
     -> action lane:
        identity-verifier -> action-agent -> authorization-policy-verifier
        -> action-agent executes -> composer -> verifier gates -> sender
     -> escalation lane:
        escalation-packager -> escalation-coordinator -> tracker-agent
        -> follow-up-agent -> composer -> verifier gates -> sender
     -> KB self-heal lane:
        kb-author -> drift-monitor
```

## Case Record Coordination

Agents communicate through the Case Record, not through hidden transcript state. The Case Record stores ticket id, customer/account, identity status, classification, pending reply and claim citations, action plan reference, escalation packet, KB work, metrics, lane states, kill-switch flags, and append-only audit log.

The Case Record schema is `schemas/case-record.schema.json`. Account/billing actions use `schemas/action-plan.schema.json`.

## Lanes and Gates

### Intake and Triage

- `intake-watcher` reads `~~support platform` and `~~email`.
- `triage-agent` reads `~~knowledge base` and `~~project tracker`.
- `triage-agent` writes priority, category, owner, and links back to `~~support platform`.
- P1, legal, security, or churn-risk cases page `~~chat` and route to human queue.

### Grounded Answer and Send

- `researcher` reads `~~knowledge base`, `~~support platform`, `~~CRM`, and `~~cloud storage`.
- `composer` creates a pending reply and claim inventory.
- `grounding-verifier` blocks stale or uncited factual/policy claims.
- `tone-verifier` blocks hostile or off-brand output.
- `multilingual-safety-verifier` blocks unsafe non-English replies.
- `sender` writes to `~~support platform` or `~~email`.
- `hooks/grounding-gate.sh` independently fails closed before customer-send tool patterns.

### Identity and Account/Billing Actions

- `identity-verifier` reads `~~CRM` and `~~identity`.
- `action-agent` builds a structured Action Plan; it never executes raw customer text.
- `authorization-policy-verifier` blocks unauthorized, over-limit, or suspicious actions.
- `action-agent` writes approved actions to `~~billing` or `~~identity` and logs to `~~CRM`.
- `hooks/identity-gate.sh` independently fails closed before account/billing write tool patterns.

### Escalation

- `escalation-packager` builds a complete packet.
- `escalation-coordinator` blocks incomplete packets.
- `tracker-agent` writes `~~project tracker` and posts `~~chat`.
- `follow-up-agent` watches status and updates the customer through the answer gates.

### KB Self-Heal

- `kb-author` creates or updates `~~knowledge base` after dedupe.
- `drift-monitor` files `~~project tracker` issues when reopen rate, CSAT delta, groundedness, multilingual safety, verifier blocks, or staleness thresholds regress.

## Per-Lane Kill-Switch

Each lane has a `laneStates.<lane>.killSwitch` boolean and `mode` in the Case Record. A tripped kill-switch drops only that lane to draft-only or paused operation. Other lanes continue running.

Expected modes:

- `autonomous`: lane can write externally after gates pass.
- `draft-only`: lane can prepare Case Record output but cannot act externally.
- `paused`: lane does not proceed until human clears the state.

Kill-switches are used for verifier block streaks, anomaly auto-pauses, quality regressions, incident response, or operator override. Clearing a kill-switch requires an auditable Case Record entry.

## Metrics Watched by the Operator

| Signal | Green | Alert |
|---|---:|---:|
| P1 detection recall | >= 98% | < 98% |
| Mis-route rate | <= 5% | > 5% |
| Answer groundedness | >= 98% | < 98% |
| Hallucination escapes | 0 | > 0 |
| Actions without verified identity | 0 | > 0 |
| Reversed actions | <= 1% | > 1% |
| Hand-off completeness | 100% | < 100% |
| Stale escalations | 0 | > 24h |
| Reopen rate | <= 8% | > 8% |
| CSAT delta vs human | <= 5 pts | > 5 pts |
