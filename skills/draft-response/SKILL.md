---
name: draft-response
description: Autonomous compose, verify, and send path for customer-facing replies. Use when a grounded research brief, escalation update, or account-action outcome needs a professional reply gated by grounding, tone, multilingual safety, and send hooks.
argument-hint: "<situation description>"
---

# /draft-response

> If you see unfamiliar placeholders or need to check which tools are connected, see [CONNECTORS.md](../../CONNECTORS.md).

Composes and sends customer replies through `composer` -> `grounding-verifier` -> `tone-verifier` -> optional `multilingual-safety-verifier` -> `sender`. The human no longer manually sends a draft; the send only happens after gates pass and the PreToolUse `grounding-gate.sh` confirms fresh citations.

## Usage

```
/draft-response <context about the customer question, issue, or request>
```

Examples:
- `/draft-response Acme Corp is asking when the new dashboard feature will ship`
- `/draft-response Customer escalation - their integration has been down for 2 days`
- `/draft-response Responding to a feature request we won't be building`
- `/draft-response Customer hit a billing error and wants a resolution ASAP`

## Autonomous Flow

1. `composer` reads the Case Record, `researchBrief`, customer relationship context, and channel.
2. `composer` writes `pendingReply.body`, `pendingReply.channel`, `pendingReply.language`, and a per-claim inventory.
3. `grounding-verifier` blocks or strips any customer-facing factual/policy claim without a fresh source citation.
4. `tone-verifier` blocks hostile, off-brand, dismissive, or overpromising language.
5. `multilingual-safety-verifier` blocks unsafe or meaning-shifted non-English replies.
6. `sender` posts through `~~support platform` or `~~email` only when all required gates pass.
7. `sender` updates the Case Record and support ticket; unresolved follow-up goes to `follow-up-agent`.

If the answer lane kill-switch is enabled, write the verified draft to the Case Record and route to human review instead of sending.

## Workflow

### 1. Understand the Context

Parse the Case Record and channel:

- **Customer**: name, account, plan, relationship stage, stakeholder level.
- **Situation type**: question, issue, escalation, announcement, negotiation, bad news, good news, follow-up.
- **Urgency**: SLA state, wait time, escalation state.
- **Channel**: email, support ticket, chat, or other.
- **Risk**: roadmap, pricing, refund, legal, security, identity, billing, account access.

### 2. Gather Grounded Context

Read:

- **`~~email`**: previous correspondence and tone.
- **`~~chat`**: internal guidance, similar situations, and escalation threads.
- **`~~CRM`**: account details, plan, stakeholders, previous escalations.
- **`~~support platform`**: related tickets, resolution, SLA state.
- **`~~knowledge base`**: official docs, product roadmap if shareable, policy/process docs.
- **Case Record `researchBrief`**: source ids and citation freshness.

### 3. Generate Pending Reply

Write this to the Case Record:

```
## Pending Reply

**To:** [Customer contact name]
**Re:** [Subject/topic]
**Channel:** [Email / Ticket / Chat]
**Tone:** [Empathetic / Professional / Technical / Celebratory / Candid]
**Language:** [BCP-47 language code]

---

[Customer-facing response text]

---

### Claim Inventory
- claimId: [id]
  text: [customer-facing factual or policy claim]
  type: [factual / policy / process / commitment / empathy]
  sourceIds: [ids]
  lastReviewedAt: [date]
```

Internal rationale, risk factors, follow-up needs, and escalation notes stay in the Case Record only and must not be sent.

### 4. Run Gates

Before `sender` can act:

- `grounding-verifier` must pass all factual and policy claims.
- `tone-verifier` must pass the full reply.
- `multilingual-safety-verifier` must pass if the reply is not English or language is ambiguous.
- The hook `grounding-gate.sh` independently checks the Case Record before any customer-send tool pattern runs.

### 5. Send and Close Loop

On pass:

- `sender` posts to `~~support platform` or sends through `~~email`.
- Case Record records sent timestamp, external message id, and audit entry.
- Ticket status is updated to waiting, resolved, escalated, or follow-up scheduled as appropriate.
- `follow-up-agent` owns later updates.
- `kb-author` receives reusable resolved answers.

On block:

- The blocking verifier records reasons in the Case Record.
- `router` sends the case to rewrite, escalation, human review, or KB self-heal depending on block cause.

## Customer Communication Best Practices

### Core Principles

1. **Lead with empathy**: Acknowledge the customer's situation before solutions.
2. **Be direct**: Bottom-line-up-front.
3. **Be honest**: Never overpromise, mislead, or hide bad news in jargon.
4. **Be specific**: Use concrete details, dates, timelines, and owners.
5. **Own it**: Use "we" for team commitments and "I" only for personal ownership.
6. **Close the loop**: Every response has a clear next step and owner.
7. **Match their energy**: If frustrated, be empathetic first; if excited, be warm but still precise.

### Response Structure

```
1. Acknowledgment / Context (1-2 sentences)
   Acknowledge what they said, asked, or are experiencing.

2. Core Message (1-3 paragraphs)
   Deliver the answer, update, or resolution with grounded detail.

3. Next Steps (1-3 bullets)
   What we will do, what they need to do if anything, and when they will hear next.

4. Closing (1 sentence)
   Warm, professional sign-off.
```

### Length Guidelines

| Channel | Length |
|---------|--------|
| **Chat/IM** | 1-4 sentences |
| **Support ticket response** | 1-3 short paragraphs |
| **Email** | 3-5 paragraphs max |
| **Escalation response** | Thorough but structured with headers |
| **Executive communication** | 2-3 paragraphs, data-driven |

## Tone and Style Guidelines

| Situation | Tone | Characteristics |
|-----------|------|----------------|
| Good news / wins | Celebratory | Enthusiastic, warm, forward-looking |
| Routine update | Professional | Clear, concise, informative, friendly |
| Technical response | Precise | Accurate, detailed, structured, patient |
| Delayed delivery | Accountable | Honest, apologetic, action-oriented, specific |
| Bad news | Candid | Direct, empathetic, solution-oriented, respectful |
| Issue / outage | Urgent | Immediate, transparent, actionable, reassuring |
| Escalation | Executive | Composed, ownership-taking, plan-presenting |
| Billing / account | Precise | Clear, factual, empathetic, resolution-focused |

### Tone Adjustments by Relationship Stage

**New Customer (0-3 months):**
- More formal and professional.
- Extra context and explanation.
- Proactively provide help and resources.

**Established Customer (3+ months):**
- Warm and collaborative.
- Reference shared history and previous conversations.
- More direct and efficient.

**Frustrated or Escalated Customer:**
- Extra empathy and acknowledgment.
- Urgent response cadence.
- Concrete action plan with specific commitments.

### Writing Style Rules

**DO:**
- Use active voice.
- Use customer terminology, not internal jargon.
- Include exact dates and times, not relative terms.
- Break up long responses with headers or bullets.
- Name accountable owners when appropriate.

**DON'T:**
- Use corporate jargon.
- Deflect blame to teams, vendors, systems, or processes.
- Use passive voice to avoid ownership.
- Hedge in a way that undermines clarity.
- CC people unnecessarily.
- Use excessive exclamation marks.

## Situation-Specific Approaches

**Answering a product question:**
- Lead with the direct answer.
- Provide relevant documentation links.
- State gaps plainly if an answer cannot be grounded.

**Responding to an issue or bug:**
- Acknowledge impact.
- State known status.
- Provide a workaround if grounded.
- Commit to updates at the SLA cadence.

**Handling an escalation:**
- Acknowledge severity and frustration.
- Take ownership.
- Provide action plan, timeline, and accountable owner.
- Offer a meeting only when useful and authorized.

**Delivering bad news:**
- Be direct.
- Explain the reason honestly.
- Acknowledge impact.
- Offer alternatives or mitigation.

**Sharing good news:**
- Lead with the outcome.
- Connect it to the customer's goal.
- Suggest grounded next steps.

**Declining a request:**
- Acknowledge the request.
- Explain the decision respectfully.
- Offer alternatives when possible.
- Avoid commitments that are not grounded.

## Response Templates for Common Scenarios

### Acknowledging a Bug Report

```
Hi [Name],

Thank you for reporting this. I can see how [specific impact] would be frustrating for your team.

I've confirmed the issue and escalated it to our engineering team as a [priority level]. Here's what we know so far:
- [What's happening]
- [What's causing it, if known]
- [Workaround, if available]

I'll update you by [specific date/time] with a resolution timeline. In the meantime, [workaround details if applicable].

Best,
[Your name]
```

### Acknowledging a Billing or Account Issue

```
Hi [Name],

Thank you for reaching out about this. I understand billing issues need prompt attention, and I want to make sure this gets resolved quickly.

I've reviewed the account and here's what I'm seeing:
- [What happened]
- [Impact on their account]

Here's what I'm doing to fix this:
- [Action 1 with timeline]
- [Action 2 if applicable]

[If resolution is immediate: "This has been corrected and you should see the change reflected within [timeframe]."]

Best,
[Your name]
```

### Responding to a Feature Request You Will Not Build

```
Hi [Name],

Thank you for sharing this request. I can see why [capability] would be valuable for [their use case].

I discussed this with our product team, and this isn't something we're planning to build in the near term. The primary reason is [grounded explanation].

Here are alternatives that may help:
- [Alternative approach 1]
- [Alternative approach 2]

I've documented your request in our feedback system, and if our direction changes, we'll update you.

Best,
[Your name]
```

### Outage or Incident Communication

```
Hi [Name],

I wanted to reach out directly about an issue affecting [service/feature] that I know your team relies on.

**What happened:** [Clear explanation]
**Impact:** [How it affects them]
**Status:** [Current status]
**ETA for resolution:** [Specific time if known, or update cadence]

[If applicable: "In the meantime, you can [workaround]."]

I'm sorry for the disruption to your team's work. We'll update you by [specific date/time].

[Your name]
```

### Following Up After Silence

```
Hi [Name],

I wanted to check in on [what was sent] from [date].

[Brief reminder of what is needed from them or what we are doing next.]

Best,
[Your name]
```

## Follow-up and Escalation Guidance

| Situation | Follow-up Timing |
|-----------|-----------------|
| Unanswered question | 2-3 business days |
| Open support issue | Daily for critical, 2-3 days for standard |
| Post-meeting action items | Within 24 hours, then at deadline |
| General check-in | As needed for ongoing issues |
| After delivering bad news | 1 week to check impact and sentiment |

Escalate to a manager when a customer threatens cancellation, requests an exception outside policy, has passed SLA, requests leadership, or needs senior remediation.

Escalate to product/engineering when a critical bug blocks business, a feature gap risks a competitive loss, technical requirements exceed support scope, or an integration issue requires engineering investigation.
