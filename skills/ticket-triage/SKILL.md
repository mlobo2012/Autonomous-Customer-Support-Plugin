---
name: ticket-triage
description: Autonomous intake, classification, priority, duplicate detection, write-back, and routing for support tickets. Use when a new ticket needs category, P1-P4 priority, owner/lane assignment, duplicate checks, known-issue lookup, and support-platform triage fields written back.
argument-hint: "<ticket or issue description>"
---

# /ticket-triage

> If you see unfamiliar placeholders or need to check which tools are connected, see [CONNECTORS.md](../../CONNECTORS.md).

Autonomously categorizes, prioritizes, writes triage fields back, and routes an incoming support ticket through `intake-watcher` -> `triage-agent` -> `router`.

## Autonomous Flow

1. `intake-watcher` reads new tickets from `~~support platform` and support inbox messages from `~~email`.
2. `intake-watcher` opens or updates the durable Case Record through `case-memory-service`.
3. `triage-agent` classifies category, priority, product area, duplicate state, known issue state, and routing owner.
4. `triage-agent` writes priority, category, owner, known issue links, and duplicate links back to `~~support platform`.
5. `router` assigns the case to answer, action, escalation, KB self-heal, or human lane.

If the triage lane kill-switch is enabled in `laneStates.triage`, write a draft triage assessment to the Case Record and route to the human queue instead of writing external fields.

## Usage

```
/ticket-triage <ticket text, customer message, or issue description>
```

Examples:
- `/ticket-triage Customer says their dashboard has been showing a blank page since this morning`
- `/ticket-triage "I was charged twice for my subscription this month"`
- `/ticket-triage User can't connect their SSO - getting a 403 error on the callback URL`
- `/ticket-triage Feature request: they want to export reports as PDF`

## Workflow

### 1. Parse the Issue

Read the incoming message and Case Record. Extract:

- **Core problem**: What is the customer actually experiencing?
- **Symptoms**: What behavior or error are they seeing?
- **Customer context**: account, plan, history, ARR at risk, or prior escalations from `~~CRM`
- **Urgency signals**: blocked workflow, production impact, number of users affected, SLA age
- **Emotional state**: frustrated, confused, matter-of-fact, escalating
- **External refs**: ticket id, email thread, duplicate tickets, known issue ids

### 2. Categorize and Prioritize

Using the category taxonomy and P1-P4 framework below:

- Assign a primary category and optional secondary category.
- Assign a P1-P4 priority based on impact and urgency.
- Identify product area and likely owner.
- Record the reason in `classification.routingReason`.

### 3. Check Duplicates and Known Issues

Before routing, check:

- **~~support platform**: similar open or recently resolved tickets.
- **~~knowledge base**: known issues, documented workarounds, and existing articles.
- **~~project tracker**: existing bug reports or feature requests.

If a duplicate is found, link the ticket, add new evidence to the existing issue, and bump priority if the new report changes impact.

### 4. Write Back and Route

`triage-agent` writes these fields to `~~support platform`:

- priority
- category and secondary category
- owner or queue
- product area
- duplicate ticket link
- known issue / tracker link

`router` then assigns the Case Record:

- Answer lane -> `researcher`
- Account/billing action lane -> `identity-verifier`
- Escalation lane -> `escalation-packager`
- Resolved knowledge gap -> `kb-author`
- P1, legal, security, or churn-risk -> human queue with `~~chat` page

### 5. Generate Triage Record

```
## Triage: [One-line issue summary]

**Category:** [Primary] / [Secondary if applicable]
**Priority:** [P1-P4] - [Brief justification]
**Product area:** [Area/team]
**Route:** [Autonomous lane or human queue]

### Issue Summary
[2-3 sentence summary of what the customer is experiencing]

### Key Details
- **Customer:** [Name/account if known]
- **Impact:** [Who and what is affected]
- **Workaround:** [Available / Not available / Unknown]
- **Related tickets:** [Links to similar issues if found]
- **Known issue:** [Yes - link / No]

### Write-Back
- **~~support platform fields updated:** [priority/category/owner/product area/status]
- **Case Record updated:** [caseRecordId]

### Routing Decision
**Route to:** [researcher / identity-verifier / escalation-packager / kb-author / human queue]
**Why:** [Brief reasoning]

### Initial Customer Posture
[Grounded, source-backed acknowledgment to be handed to composer if the answer lane is selected]

### Internal Notes
- [What has been checked or ruled out]
- [Reproduction hints if it is a bug]
- [Escalation triggers to watch]
```

## Safety and Human-in-Loop

- P1 cases never run through autonomous answer/action lanes; `router` pages on-call through `~~chat`.
- Legal, security, executive escalation, or churn-risk language routes to human review.
- Mis-route rate alert threshold: > 5% over rolling 100 tickets.
- P1 detection recall alert threshold: < 98%.
- Intake-to-triage latency alert threshold: > 2 min p90.

## Category Taxonomy

Assign every ticket a **primary category** and optionally a **secondary category**:

| Category | Description | Signal Words |
|----------|-------------|-------------|
| **Bug** | Product is behaving incorrectly or unexpectedly | Error, broken, crash, not working, unexpected, wrong, failing |
| **How-to** | Customer needs guidance on using the product | How do I, can I, where is, setting up, configure, help with |
| **Feature request** | Customer wants a capability that doesn't exist | Would be great if, wish I could, any plans to, requesting |
| **Billing** | Payment, subscription, invoice, or pricing issues | Charge, invoice, payment, subscription, refund, upgrade, downgrade |
| **Account** | Account access, permissions, settings, or user management | Login, password, access, permission, SSO, locked out, can't sign in |
| **Integration** | Issues connecting to third-party tools or APIs | API, webhook, integration, connect, OAuth, sync, third-party |
| **Security** | Security concerns, data access, or compliance questions | Data breach, unauthorized, compliance, GDPR, SOC 2, vulnerability |
| **Data** | Data quality, migration, import/export issues | Missing data, export, import, migration, incorrect data, duplicates |
| **Performance** | Speed, reliability, or availability issues | Slow, timeout, latency, down, unavailable, degraded |

### Category Determination Tips

- If the customer reports both a bug and a feature request, the bug is primary.
- If they cannot log in due to a product defect, category is **Bug**, not Account; root cause drives category.
- "It used to work and now it doesn't" means **Bug**.
- "I want it to work differently" means **Feature request**.
- "How do I make it work?" means **How-to**.
- When in doubt, lean toward **Bug** and investigate rather than dismissing.

## Priority Framework

### P1 - Critical

**Criteria:** Production system down, data loss or corruption, security breach, all or most users affected.

- Customer cannot use the product at all.
- Data is being lost, corrupted, or exposed.
- A security incident is in progress.
- The issue is worsening or expanding in scope.

**SLA expectation:** Respond within 1 hour. Continuous work until resolved or mitigated. Updates every 1-2 hours.

### P2 - High

**Criteria:** Major feature broken, significant workflow blocked, many users affected, no workaround.

- A core workflow is broken but the product is partially usable.
- Multiple users are affected or a key account is impacted.
- The issue is blocking time-sensitive work.
- No reasonable workaround exists.

**SLA expectation:** Respond within 4 hours. Active investigation same day. Updates every 4 hours.

### P3 - Medium

**Criteria:** Feature partially broken, workaround available, single user or small team affected.

- A feature is not working correctly but a workaround exists.
- The issue is inconvenient but not blocking critical work.
- A single user or small team is affected.
- The customer is not escalating urgently.

**SLA expectation:** Respond within 1 business day. Resolution or update within 3 business days.

### P4 - Low

**Criteria:** Minor inconvenience, cosmetic issue, general question, feature request.

- Cosmetic or UI issues that do not affect functionality.
- Feature requests and enhancement ideas.
- General questions or how-to inquiries.
- Issues with simple, documented solutions.

**SLA expectation:** Respond within 2 business days. Resolution at normal pace.

### Priority Escalation Triggers

Automatically bump priority up when:

- Customer has waited longer than SLA allows.
- Multiple customers report the same issue.
- Customer explicitly escalates or mentions executive involvement.
- A workaround stops working.
- The issue expands in scope: more users, more data, new symptoms.

## Routing Rules

| Route to | When |
|----------|------|
| **Tier 1 / answer lane** | How-to questions, known issues with documented solutions, billing inquiries that do not require a write, password-reset guidance |
| **Tier 2 / senior support** | Bugs requiring investigation, complex configuration, integration troubleshooting, account issues |
| **Engineering / escalation lane** | Confirmed bugs needing code fixes, infrastructure issues, performance degradation |
| **Product** | Feature requests with significant demand, design decisions, workflow gaps |
| **Security** | Data access concerns, vulnerability reports, compliance questions |
| **Billing/Finance / action lane** | Refund requests, contract disputes, billing adjustments; must pass identity and authorization gates |

## Duplicate Detection

1. **Search by symptom**: similar error messages or descriptions.
2. **Search by customer**: open ticket for the same account and issue.
3. **Search by product area**: recent tickets in the same feature area.
4. **Check known issues**: compare against documented known issues.

If a duplicate is found:

- Link the new ticket to the existing one.
- Add any new information to the existing ticket or tracker issue.
- Notify through the answer lane only after grounding and tone gates pass.
- Bump priority if the new report adds urgency.

## Auto-Response Templates by Category

These templates are starting material for `composer`; they are not sent until `grounding-verifier`, `tone-verifier`, and any required `multilingual-safety-verifier` pass.

### Bug - Initial Response

```
Thank you for reporting this. I can see how [specific impact] would be disruptive for your work.

I've logged this as a [priority] issue and our team is investigating. [If workaround exists: "In the meantime, you can [workaround]."]

I'll update you within [SLA timeframe] with what we find.
```

### How-to - Initial Response

```
Great question. [Direct answer or link to documentation]

[If more complex: "Here are the steps:"]
[Steps or guidance]

I'll keep this ticket open while we confirm it works for you.
```

### Feature Request - Initial Response

```
Thank you for this suggestion. I can see why [capability] would be valuable for your workflow.

I've documented this and shared it with our product team. While I can't commit to a specific timeline, your feedback directly informs roadmap priorities.

[If alternative exists: "In the meantime, [alternative] may help with a similar outcome."]
```

### Billing - Initial Response

```
I understand billing issues need prompt attention.

I'm reviewing the account and will handle the next step through our verified billing process. If an account or billing write is needed, it will run only after identity and authorization gates pass.
```

### Security - Initial Response

```
Thank you for flagging this. We take security concerns seriously and are reviewing this immediately.

I've routed this to the security owner and will follow the security response process for updates.
```

## Triage Best Practices

1. Read the full ticket before categorizing.
2. Categorize by root cause, not just symptom.
3. When in doubt on priority, err higher and de-escalate later.
4. Always check duplicates and known issues before routing.
5. Write internal notes that help the next owner continue without re-asking.
6. Include what has already been checked or ruled out.
7. Flag repeated patterns even when each individual ticket is low priority.
