---
name: customer-escalation
description: Autonomous closed-loop escalation for engineering, product, security, or leadership. Use when a case needs a complete packet, verifier gate, tracker issue, chat post, and customer follow-up without making the customer repeat context.
argument-hint: "<issue summary> [customer name]"
---

# /customer-escalation

> If you see unfamiliar placeholders or need to check which tools are connected, see [CONNECTORS.md](../../CONNECTORS.md).

Runs Improvement 4: `escalation-packager` -> `escalation-coordinator` -> `tracker-agent` -> `follow-up-agent`.

## Usage

```
/customer-escalation <issue description> [customer name or account]
```

Examples:
- `/customer-escalation API returning 500 errors intermittently for Acme Corp`
- `/customer-escalation Data export is missing rows - 3 customers reported this week`
- `/customer-escalation SSO login loop affecting all Enterprise customers`
- `/customer-escalation Customer threatening to churn over missing audit log feature`

## Autonomous Flow

1. `escalation-packager` builds a structured brief from the Case Record and connected systems.
2. `escalation-coordinator` adversarially checks completeness and blocks incomplete packets.
3. `tracker-agent` creates or updates the `~~project tracker` issue and posts the escalation to `~~chat`.
4. `follow-up-agent` watches tracker status and sends customer updates through the same Case Record and send gates.
5. On resolution, `follow-up-agent` closes the loop with the customer and hands reusable learnings to `kb-author`.

If the escalation lane kill-switch is enabled, produce the packet and route to human review instead of writing tracker or chat.

## Workflow

### 1. Understand the Issue

Parse:

- **What's broken or needed**
- **Who's affected**
- **How long it has been happening**
- **What's been tried**
- **Why escalation is needed now**

Use the criteria below to confirm escalation rather than support-only handling.

### 2. Gather Context

- **`~~support platform`**: related tickets, customer timeline, troubleshooting.
- **`~~CRM`**: account details, ARR at risk, key contacts, previous escalations.
- **`~~chat`**: internal discussions and similar reports.
- **`~~project tracker`**: related bugs, feature requests, engineering status.
- **`~~knowledge base`**: known issues and workarounds.

### 3. Assess Business Impact

Quantify breadth, depth, duration, revenue, reputation, contractual impact, and time pressure.

### 4. Determine Escalation Target

Choose L2 Support, Engineering, Product, Security, or Leadership based on the escalation tiers below.

### 5. Structure Reproduction Steps

For bugs, document exact repro steps, expected result, actual result, environment, frequency, evidence, and what has been ruled out.

### 6. Generate Escalation Brief

```
## ESCALATION: [One-line summary]

**Severity:** [Critical / High / Medium]
**Target team:** [Engineering / Product / Security / Leadership]
**Reported by:** [autonomous customer-support system]
**Date:** [Today's date]
**Case Record:** [caseRecordId/link]

### Impact
- **Customers affected:** [Who and how many]
- **Workflow impact:** [What they cannot do]
- **Revenue at risk:** [If applicable]
- **Time in queue:** [How long this has been an issue]

### Issue Description
[Clear, concise description]

### What's Been Tried
1. [Troubleshooting step and result]
2. [Troubleshooting step and result]

### Reproduction Steps
1. [Step]
2. [Step]
3. [Step]
Expected: [X]
Actual: [Y]
Environment: [Details]

### Customer Communication
- **Last update to customer:** [Date and what was communicated]
- **Customer expectation:** [What they expect and by when]
- **Escalation risk:** [Churn, legal, SLA, executive, public risk]

### What's Needed
- [Specific ask]
- **Deadline:** [Resolution or update deadline]

### Supporting Context
- [Related tickets]
- [Internal discussions]
- [Docs, logs, screenshots, tracker refs]
```

### 7. Verify, File, Post, Follow Up

- `escalation-coordinator` blocks missing repro steps, impact assessment, target team, customer communication state, or specific ask.
- `tracker-agent` writes the issue to `~~project tracker`.
- `tracker-agent` posts the escalation to the target team in `~~chat`.
- `follow-up-agent` updates the customer through `composer`, `grounding-verifier`, `tone-verifier`, optional `multilingual-safety-verifier`, and `sender`.
- SLA breach or > $50k ARR affected pages the escalation owner.

## When to Escalate vs. Handle in Support

### Handle in Support When

- Documented solution or known workaround exists.
- It is configuration or setup support can resolve.
- The customer needs guidance or training.
- It is a known limitation with a documented alternative.
- Similar tickets were resolved at support level.

### Escalate When

- **Technical**: confirmed bug, infrastructure issue, data corruption/loss.
- **Complexity**: beyond support diagnosis, access support lacks, custom implementation.
- **Impact**: multiple customers, production down, data integrity at risk, security concern.
- **Business**: high-value customer at risk, SLA breach, executive involvement.
- **Time**: open beyond SLA or normal channels stalled.
- **Pattern**: same issue from 3+ customers, recurring supposedly fixed issue, increasing severity.

## Escalation Tiers

### L1 -> L2

**When:** Deeper investigation, specialized product knowledge, advanced troubleshooting.  
**Include:** Ticket summary, steps tried, customer context.

### L2 -> Engineering

**When:** Confirmed bug, infrastructure issue, code change, system-level investigation.  
**Include:** Repro steps, environment, logs/errors, business impact, timeline.

### L2 -> Product

**When:** Feature gap, design decision, workflow mismatch, competing customer needs.  
**Include:** Use case, business impact, request frequency, competitive pressure.

### Any -> Security

**When:** Potential data exposure, unauthorized access, vulnerability report, compliance concern.  
**Include:** Observation, affected parties, containment, urgency. Security bypasses normal tier progression.

### Any -> Leadership

**When:** High-revenue churn risk, critical SLA breach, cross-functional decision, policy exception, PR/legal risk.  
**Include:** Business context, revenue at risk, attempts so far, decision needed, deadline.

## Business Impact Assessment

| Dimension | Questions to Answer |
|-----------|-------------------|
| **Breadth** | How many customers/users are affected? Is it growing? |
| **Depth** | How severely are they impacted? Blocked vs. inconvenienced? |
| **Duration** | How long has this been going on? When does it become critical? |
| **Revenue** | What ARR is at risk? Are pending deals affected? |
| **Reputation** | Could this become public? Is this a reference customer? |
| **Contractual** | Are SLAs or contract obligations affected? |

### Severity Shorthand

- **Critical**: production down, data at risk, security breach, or multiple high-value customers affected.
- **High**: major functionality broken, key customer blocked, SLA at risk.
- **Medium**: significant issue with workaround, important but not urgent.

## Writing Reproduction Steps

1. Start from a clean state.
2. Be specific about UI paths or API calls.
3. Include exact values, dates, ids, and inputs.
4. Note environment: browser, OS, account type, feature flags, plan.
5. Capture frequency.
6. Include evidence: screenshots, logs, exact errors.
7. Note what was ruled out.

## Follow-up Cadence After Escalation

| Severity | Internal Follow-up | Customer Update |
|----------|-------------------|-----------------|
| **Critical** | Every 2 hours | Every 2-4 hours or per SLA |
| **High** | Every 4 hours | Every 4-8 hours |
| **Medium** | Daily | Every 1-2 business days |

### Follow-up Actions

- Check receiving team progress.
- Update the customer even if there is no new information.
- Adjust severity if the situation changes.
- Document all updates in the Case Record and ticket.
- Close the loop when resolved.

## De-escalation

De-escalate when root cause is support-resolvable, a workaround unblocks the customer, the issue resolves, or new information lowers severity.

When de-escalating:

- Notify the target team.
- Update the ticket and Case Record.
- Inform the customer through the send gates.
- Document learnings for `kb-author`.

## Escalation Best Practices

1. Quantify impact.
2. Include reproduction steps for bugs.
3. Be clear about the ask.
4. Set and communicate a deadline.
5. Maintain ownership of the customer relationship.
6. Follow up proactively.
7. Document the escalation trail for pattern detection.
