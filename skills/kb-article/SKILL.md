---
name: kb-article
description: Autonomous KB self-healing from resolved cases, repeated questions, and drift signals. Use when a resolution should create or update knowledge base content with dedupe, searchability, grounding, multilingual, and tone guardrails.
argument-hint: "<resolved issue or ticket>"
---

# /kb-article

> If you see unfamiliar placeholders or need to check which tools are connected, see [CONNECTORS.md](../../CONNECTORS.md).

Runs Improvement 5: `kb-author` writes self-service knowledge to `~~knowledge base`, `drift-monitor` watches quality and staleness, and `multilingual-safety-verifier` / `tone-verifier` guard customer-facing content.

## Usage

```
/kb-article <resolved issue, ticket reference, or topic description>
```

Examples:
- `/kb-article How to configure SSO with Okta - resolved this for 3 customers last month`
- `/kb-article Ticket #4521 - customer couldn't export data over 10k rows`
- `/kb-article Common question: how to set up webhook notifications`
- `/kb-article Known issue: dashboard charts not loading on Safari 16`

## Autonomous Flow

1. `kb-author` reads the resolved Case Record and source material.
2. `kb-author` deduplicates against `~~knowledge base`.
3. `kb-author` creates a new article or updates the existing article in `~~knowledge base`.
4. The Case Record stores article URL, source case ids, review date, and dedupe result.
5. `drift-monitor` watches groundedness, reopen rate, CSAT delta, multilingual safety pass rate, verifier blocks, and KB staleness.
6. `drift-monitor` files `~~project tracker` quality tickets and pages `~~chat` when thresholds trip.

If the KB self-heal lane kill-switch is enabled, write the article draft and dedupe result to the Case Record but do not publish.

## Workflow

### 1. Understand the Source Material

Parse:

- **Problem:** original issue, question, or error.
- **Solution:** resolution, workaround, or answer.
- **Audience:** user type, plan, role, configuration.
- **Frequency:** one-off or recurring.
- **Article type:** how-to, troubleshooting, FAQ, known issue, or reference.

If a ticket reference is provided:

- **`~~support platform`**: read ticket thread, resolution, and internal notes.
- **`~~knowledge base`**: search similar articles and decide update vs. create.
- **`~~project tracker`**: check related bug or feature status.

### 2. Draft and Dedupe

Use article templates, formatting standards, and searchability rules below. Include customer-language title, plain-language opening sentence, exact error messages, common synonyms, related links, category, tags, audience, and review date.

### 3. Publish or Update

`kb-author` writes:

- `~~knowledge base`: create or update article, metadata, tags, source Case Record, last-reviewed date.
- Case Record `kbWork`: article URL, dedupe result, source case ids, and audit entry.

### 4. Monitor and Self-Heal

`drift-monitor` files `~~project tracker` issues or sends a Cluster Quality Report when:

- Reopen rate exceeds 8%.
- CSAT on AI-resolved tickets trails human-resolved by more than 5 points.
- Multilingual safety-check pass rate falls below 99%.
- KB staleness exceeds 10%.
- Groundedness falls below 98%.
- Verifier-block rate exceeds 25%.
- Repeated tone blocks suggest brand-safety regression.

## Article Structure and Formatting Standards

### Universal Article Elements

Every KB article includes:

1. **Title**: clear, searchable, describes the outcome or problem.
2. **Overview**: 1-2 sentences explaining what the article covers and who it is for.
3. **Body**: structured content appropriate to the article type.
4. **Related articles**: links to relevant companion content.
5. **Metadata**: category, tags, audience, source Case Record, last updated, last reviewed.

### Formatting Rules

- Use headers to break content into scannable sections.
- Use numbered lists for sequential steps.
- Use bullet lists for non-sequential items.
- Use bold for UI element names, key terms, and emphasis.
- Use code blocks for commands, API calls, errors, and configuration.
- Use tables for comparisons and reference data.
- Use callouts for warnings, tips, and important caveats.
- Keep paragraphs short.
- Keep one idea per section.

## Writing for Searchability

Articles must be findable through customer search language.

### Title Best Practices

| Good Title | Bad Title | Why |
|------------|-----------|-----|
| "How to configure SSO with Okta" | "SSO Setup" | Specific and includes the tool name customers search for |
| "Fix: Dashboard shows blank page" | "Dashboard Issue" | Includes the symptom customers experience |
| "API rate limits and quotas" | "API Information" | Includes specific searched terms |
| "Error: 'Connection refused' when importing data" | "Import Problems" | Includes the exact error message |

### Keyword Optimization

- Include exact error messages.
- Use customer language, not internal terminology.
- Include common synonyms such as delete/remove or export/download.
- Add alternate phrasings in the overview.
- Tag with product areas and customer segment.

### Opening Sentence Formula

- **How-to**: "This guide shows you how to [accomplish X]."
- **Troubleshooting**: "If you're seeing [symptom], this article explains how to fix it."
- **FAQ**: "[Question in the customer's words]? Here's the answer."
- **Known issue**: "Some users are experiencing [symptom]. Here's what we know and how to work around it."

## Article Type Templates

### How-to Articles

```
# How to [accomplish task]

[Overview]

## Prerequisites
- [What's needed before starting]

## Steps
### 1. [Action]
[Instruction with specific details]

### 2. [Action]
[Instruction]

## Verify It Worked
[How to confirm success]

## Common Issues
- [Issue]: [Fix]

## Related Articles
- [Links]
```

Best practices:
- Start each step with a verb.
- Include the specific path.
- Mention what the user should see.
- Verify steps from a recent resolution or test.

### Troubleshooting Articles

```
# [Problem description - what the user sees]

## Symptoms
- [What the user observes]

## Cause
[Brief non-jargon explanation]

## Solution
### Option 1: [Primary fix]
[Steps]

### Option 2: [Alternative]
[Steps]

## Prevention
[How to avoid this in the future]

## Still Having Issues?
[How to get help]
```

Best practices:
- Lead with symptoms, not causes.
- Provide multiple solutions when possible.
- Include a support path.
- Keep root-cause explanation simple.

### FAQ Articles

```
# [Question in the customer's words]

[Direct answer]

## Details
[Context, nuance, or explanation]

## Related Questions
- [Link]
```

Best practices:
- Answer in the first sentence.
- Keep concise.
- Link related FAQs.

### Known Issue Articles

```
# [Known Issue]: [Brief description]

**Status:** [Investigating / Workaround Available / Fix In Progress / Resolved]
**Affected:** [Who/what is affected]
**Last updated:** [Date]

## Symptoms
[What users experience]

## Workaround
[Steps or "No workaround available"]

## Fix Timeline
[Expected fix date or current status]

## Updates
- [Date]: [Update]
```

Best practices:
- Keep status current.
- Update when the fix ships and mark resolved.
- If resolved, keep live for 30 days for customers searching old symptoms.

## Review and Maintenance Cadence

| Activity | Frequency | Who |
|----------|-----------|-----|
| **New article review** | Before publishing | Peer review + SME for technical content when needed |
| **Accuracy audit** | Quarterly | Support team reviews top-traffic articles |
| **Stale content check** | Monthly | Flag articles not updated in 6+ months |
| **Known issue updates** | Weekly | Update all open known issues |
| **Analytics review** | Monthly | Check low helpfulness and high bounce rates |
| **Gap analysis** | Quarterly | Identify top ticket topics without KB articles |

## Article Lifecycle

1. **Draft**: written, needs review or gate pass.
2. **Published**: live and available.
3. **Needs update**: flagged for revision.
4. **Archived**: no longer relevant but preserved.
5. **Retired**: removed from the knowledge base.

## When to Update vs. Create New

**Update existing** when:
- Product changed and steps need refreshing.
- Article is mostly right but missing detail.
- Feedback shows confusion in a section.
- Better workaround or solution was found.

**Create new** when:
- New feature or product area needs docs.
- Resolved ticket reveals an uncovered gap.
- Existing article covers too many topics.
- A different audience needs a different explanation.

## Linking and Categorization Taxonomy

```
Getting Started
|-- Account setup
|-- First-time configuration
|-- Quick start guides

Features & How-tos
|-- [Feature area 1]
|-- [Feature area 2]
|-- [Feature area 3]

Integrations
|-- [Integration 1]
|-- [Integration 2]
|-- API reference

Troubleshooting
|-- Common errors
|-- Performance issues
|-- Known issues

Billing & Account
|-- Plans and pricing
|-- Billing questions
|-- Account management
```

### Linking Best Practices

- Link from troubleshooting to how-to.
- Link from how-to to troubleshooting.
- Link from FAQ to detailed articles.
- Link from known issue to workaround.
- Use relative links within the KB.
- Avoid circular links unless both entry points are useful.

## KB Writing Best Practices

1. Write for the frustrated customer searching for an answer.
2. Use customer search terms.
3. Test the article or verify with a recent ticket resolution.
4. Keep one problem and one solution per article.
5. Maintain aggressively; a wrong article is worse than no article.
6. Track missing content from every support gap.
7. Measure impact by traffic, helpfulness, ticket deflection, reopen rate, and verifier blocks.
