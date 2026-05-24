---
name: customer-research
description: Autonomous grounded research path for customer questions, issue investigations, and account context. Use when the answer lane needs cited facts from knowledge base, support history, CRM, cloud storage, email, or chat before composing a reply.
argument-hint: "<question or topic>"
---

# /customer-research

> If you see unfamiliar placeholders or need to check which tools are connected, see [CONNECTORS.md](../../CONNECTORS.md).

Runs the Improvement 2 research path: `researcher` retrieves source-backed findings, stores them in the Case Record, and hands them to `composer`. Every factual or policy claim must carry a citation for `grounding-verifier`.

## Usage

```
/customer-research <question or topic>
```

## Autonomous Flow

1. `researcher` reads the Case Record and clarifies the research type.
2. `researcher` searches source tiers in order of authority.
3. Each factual or policy finding gets a source id, link or locator, and last-reviewed date.
4. Findings are written to `researchBrief` in the Case Record.
5. Gaps, contradictions, stale sources, and policy edges are recorded for `grounding-verifier` and `router`.
6. `researcher` hands the research brief to `composer`.

If the answer lane kill-switch is enabled, write the research brief and route to human review instead of composing for autonomous send.

## Workflow

### 1. Parse the Research Request

Identify the research type:

- **Customer question**: needs a direct answer.
- **Issue investigation**: whether a bug, workaround, or known issue already exists.
- **Account context**: what was previously communicated to this customer.
- **Topic research**: background that supports support work.

Clarify internally:

- Is this factual with a definitive answer?
- Is it contextual and multi-source?
- Is it exploratory?
- Is the audience customer, internal team, or leadership?

### 2. Search Available Sources

Search systematically. Do not stop at the first result; cross-reference.

**Tier 1 - Official Internal Sources (highest confidence):**
- `~~knowledge base`: product docs, runbooks, FAQs, policy documents, last-reviewed dates.
- `~~cloud storage`: internal documents, specs, guides, past research.
- Product roadmap if explicitly shareable.

**Tier 2 - Organizational Context:**
- `~~CRM`: account notes, activity history, previous answers, opportunity details.
- `~~support platform`: previous resolutions, known issues, workarounds.
- Meeting notes: decisions, commitments, and stakeholder context.

**Tier 3 - Team Communications:**
- `~~chat`: relevant channels and teammate discussions.
- `~~email`: previous correspondence.
- Calendar notes: agendas and post-meeting notes.

**Tier 4 - External Sources:**
- Official public docs, release notes, status pages, integration partner documentation.
- Public knowledge bases and help centers.

**Tier 5 - Inferred or Analogical:**
- Similar situations, analogous customers, and general best practices. Mark these as inference, not customer-facing fact.

### 3. Synthesize Findings

Write this structure to `researchBrief`:

```
## Research: [Question/Topic]

### Answer
[Clear, direct bottom line]

**Confidence:** [High / Medium / Low / Unable to determine]
[Reason for confidence]

### Key Findings

**From [Source 1]:**
- [Finding] [sourceId, lastReviewedAt]

**From [Source 2]:**
- [Finding] [sourceId, lastReviewedAt]

### Claim Inventory
- claim: [text]
  type: [factual / policy / process / commitment]
  sourceIds: [ids]
  freshness: [fresh / stale / missing]

### Context & Nuance
[Caveats, edge cases, account-specific context]

### Sources
1. [Source id/name/link] - [what it contributed] - [last reviewed]

### Gaps & Unknowns
- [What could not be confirmed]
- [What needs subject matter review]
```

### 4. Handle Insufficient Sources

If connected sources do not yield a grounded answer:

- Record the gap in `researchBrief.gaps`.
- Use external sources only as low-confidence context unless official and current.
- Mark customer-facing claims as unverifiable so `grounding-verifier` blocks or strips them.
- Route pricing, legal, security, roadmap, refund, or contractual gaps to human review.

### 5. Customer-Facing Considerations

Flag before composition:

- Product roadmap, pricing, legal, security, refund, or contract-specific topics.
- Differences from prior customer communication.
- Unsupported commitments or timelines.
- Stale sources older than 90 days.

### 6. Knowledge Capture

When research reveals a reusable answer or gap:

- Write a KB candidate in the Case Record.
- Hand resolved candidates to `kb-author`.
- Let `drift-monitor` track recurring gaps and stale-source patterns.

## Source Prioritization and Confidence

### Confidence by Source Tier

| Tier | Source Type | Confidence | Notes |
|------|-------------|------------|-------|
| 1 | Official internal docs, KB, policies | **High** | Trust unless clearly outdated; check dates |
| 2 | CRM, support tickets, meeting notes | **Medium-High** | May be subjective or incomplete |
| 3 | Chat, email, calendar notes | **Medium** | Informal and may be out of context |
| 4 | Web, forums, third-party docs | **Low-Medium** | May not reflect this product/account |
| 5 | Inference, analogies, best practices | **Low** | Clearly flag as inference |

### Confidence Levels

**High Confidence:**
- Confirmed by official documentation or authoritative source.
- Multiple reliable sources corroborate it.
- Information is current and review date is within policy.

**Medium Confidence:**
- Found in informal sources but not official docs.
- Single source without corroboration.
- Slightly outdated but likely valid.

**Low Confidence:**
- Inferred from related information.
- Sources are outdated or unreliable.
- Contradictory information exists.

**Unable to Determine:**
- No relevant information found.
- Requires specialized expertise unavailable in sources.

## Handling Contradictions

1. Note the contradiction explicitly.
2. Prefer the more authoritative and recent source.
3. Present both internally with context.
4. Route unresolved contradictions to `router`.
5. For customer-facing answers, use the conservative grounded position or block.

## When to Escalate vs. Answer Directly

### Answer Directly When

- Official documentation clearly addresses the question.
- Multiple reliable sources corroborate the answer.
- The question is factual and non-sensitive.
- The answer does not involve commitments, timelines, pricing, legal, or security topics.

### Escalate or Verify When

- Product roadmap commitments or timelines are involved.
- Pricing, legal terms, or contract-specific issues are involved.
- Security, compliance, privacy, or data handling questions are involved.
- The answer could set a precedent.
- Sources contradict each other.
- The customer has custom configuration.
- The customer is at risk and a wrong answer would worsen the situation.

### Escalation Path

1. **Subject matter expert** for technical or domain-specific questions.
2. **Product team** for roadmap, feature, or capability questions.
3. **Legal/compliance** for terms, privacy, security, or regulatory questions.
4. **Billing/finance** for pricing, invoices, payments, refunds, or credits.
5. **Engineering** for custom configurations, bugs, or root cause.
6. **Leadership** for strategic decisions, exceptions, or high-stakes cases.

## Research Documentation for Team Knowledge Base

Document research when it is recurring, expensive to answer, corrects a misunderstanding, synthesizes several sources, or includes nuance that is easy to get wrong.

```
## [Question/Topic]

**Last Verified:** [date]
**Confidence:** [level]

### Answer
[Clear, direct answer]

### Details
[Supporting detail, context, and nuance]

### Sources
[Where this information came from]

### Related Questions
[Other questions this might help answer]

### Review Notes
[When to re-verify, what might change this answer]
```

### Knowledge Base Hygiene

- Date-stamp all entries.
- Flag entries tied to product versions or features.
- Review and update entries quarterly or sooner for high-risk policy.
- Archive no-longer-relevant entries.
- Tag entries by topic, product area, and customer segment.
