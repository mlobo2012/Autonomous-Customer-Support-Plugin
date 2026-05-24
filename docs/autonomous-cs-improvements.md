# From Co-Pilot to Autonomous: 5 Improvements for the Customer-Support Plugin

**Owner:** Customer-Support PM · **Repo:** `customer-support` plugin v1.2.0 (this worktree) · **Version:** v2

> **Changelog (v1 → v2):** revised after an adversarial self-critique ([`evidence/self-critique-r1.md`](../evidence/self-critique-r1.md)) — added a consolidated connector READ/WRITE coverage map, named the hand-off flow for each improvement, specified Improvement 5's human hand-off artifact, and reframed the soft confidence threshold so the load-bearing gate is the binary source-freshness check.

This plugin is a good *co-pilot*. Every skill ends by drafting something and asking a human for permission to act. The job here is to specify the 5 changes that turn it into an **autonomous, multi-agent support system that acts on real systems**, where a human no longer drives each ticket — they watch metrics and take the rare escalation. Every external claim below is verified in [`evidence/citations-verification.md`](../evidence/citations-verification.md) (tags `C1`–`C9`); generic CS advice is explicitly out of scope.

---

## Where the plugin stops being autonomous

The plugin ships exactly **five skills**, and each one is a human-invoked slash command that ends in a permission question:

1. **`skills/ticket-triage/SKILL.md`** — ends `### 6. Offer Next Steps` (line 93) with `"Want me to draft a full response to the customer?"` (96), `"Want me to check if this is a known bug in the tracker?"` (98), `"Should I escalate this? I can package it with /customer-escalation."` (99).
2. **`skills/draft-response/SKILL.md`** — drafts a reply tagged `### Notes for You (internal — do not send)` (line 85), then asks `"Want me to adjust the tone?..."` (108) and `"Want me to draft the internal escalation note as well?"` (112). The human sends.
3. **`skills/customer-research/SKILL.md`** — ends `### Recommended Next Steps` (line 98) with `Offer to draft the customer response: "Want me to draft a response to the customer based on these findings?"` (124) and `"Want me to create a FAQ entry based on this research?"` (131).
4. **`skills/customer-escalation/SKILL.md`** — ends `### 7. Offer Next Steps` (line 116) with `"Want me to post this in a ~~chat channel for the target team?"` (119) and `"Want me to set a follow-up reminder to check on this?"` (121).
5. **`skills/kb-article/SKILL.md`** — ends `### 4. Offer Next Steps` (line 77) with `"Want me to check if a similar article already exists in your ~~knowledge base?"` (80) and `"Want me to draft a companion article...?"` (82).

**The connector verbs are read-only.** Every place a skill touches a connected system, the verb is *Pull / Check / Search / Review*:

- `kb-article` line 39: "**Pull** the ticket thread"; line 40: "**Check** if a similar article already exists"; line 41: "**Check** if there's a related bug."
- `ticket-triage` line 49: "**Search** for similar open or recently resolved tickets"; line 50: "**Check** for known issues"; line 51: "**Check** if there's an existing bug report."
- `customer-research` lines 50–51: "**search** for the topic in relevant channels"; "**search** for previous correspondence."
- `customer-escalation` lines 43–47: read-only lists of "Related tickets," "Account details," "Internal discussions," "engineering status."

The **only** write verb in the entire plugin is gated behind a question: `"Want me to post this in a ~~chat channel...?"` (`customer-escalation` line 119). Nothing issues a refund, posts a customer reply, updates a CRM record, transitions a ticket, or files a tracker issue on its own.

**Four structural absences** keep it a co-pilot:

1. **No autonomous loop / intake.** Work only starts when a human types `/triage`, `/research`, etc. Nothing watches the `~~support platform` queue and picks tickets up.
2. **Read-only MCP — no write-back.** Connectors are read surfaces (above). The agent proposes; the human acts.
3. **No cross-turn state / memory.** Each command parses its input fresh. There is no durable case object; `customer-research` line 111 literally asks the human "Any `~~chat` channels I should check?" instead of carrying context forward. Per `C7` (Lost in the Middle, arXiv:2307.03172), stuffing state into the chat transcript is unreliable — state must be externalised.
4. **No verification / identity / authorization gate.** Nothing confirms a customer's identity before an account action, and nothing grounds a factual or policy claim against a fresh source before it is sent.

---

## Nine failure modes we must engineer against

Each is a concrete, evidenced way autonomous support breaks. (Full sources in the ledger.)

1. **Context loss across turns** — LLMs under-use mid-context information; conversation state held only in the transcript degrades (`C7`: accuracy drops significantly when relevant info sits in the middle of long context).
2. **Confident-but-wrong on stale knowledge** — `C2`: Cursor's bot "Sam" (Apr 2025) invented a one-device login policy that never existed; users cancelled before the company could intervene. `C1`: Air Canada's bot gave a wrong bereavement-fare policy.
3. **Botched hand-off / escalation** — `C9`: 33% of customers rank being made to repeat themselves to multiple reps as their single most frustrating experience (HubSpot Research); 72% call it poor service (Dimensional Research).
4. **Identity / auth before an account action** — `C6`: Scattered Spider social-engineered MGM's help desk in a ~10-minute call (Sep 2023), reaching Okta/Azure admin and deploying ransomware; ~US$100M Q3 impact.
5. **Refund / policy edge cases** — `C1`: *Moffatt v. Air Canada* (2024 BCCRT 149) — the airline was held liable for its chatbot's wrong refund/fare advice and ordered to pay C$812.02; "the bot is a separate entity" was rejected as a defence.
6. **Fraud / abuse / prompt-injection** — `C3`: a Chevrolet dealer's ChatGPT bot (Dec 2023) was talked into "agreeing" to sell a 2024 Tahoe for $1 with "no takesies backsies."
7. **De-escalation / brand safety** — `C4`: DPD's chatbot (18 Jan 2024), after an update, swore and wrote a poem calling itself "a useless chatbot" and DPD "the worst delivery firm in the world."
8. **Multilingual safety** — `C8`: translating unsafe prompts into low-resource languages bypassed GPT-4 safety ~79% of the time (arXiv:2310.02446). English-only guardrails do not transfer.
9. **Silent "resolved" that wasn't** — `C5`: Klarna's AI handled 2.3M chats (≈700 agents, 67% of chats) but the CEO later admitted quality dropped — "not sustainable" — and rehired humans into a hybrid model. Closure ≠ resolution.

---

## The five improvements

Naming convention: agents are **proper-noun roles** (e.g., **Intake Watcher**), not "an agent." Several improvements use an **adversarial verifier** — an agent that can *block* another agent's output before it reaches the customer.

### Improvement 1 — Autonomous Intake & Triage Loop (replaces `/ticket-triage`)

**(1) Failure mode it closes + evidence.** Context loss across turns (`C7`) and the lack of any autonomous intake. Today nothing watches the queue.

**(2) The multi-agent change.** Three roles. **Intake Watcher** subscribes to the `~~support platform` (Intercom) and the support inbox on `~~email` (MS365); on a new ticket it opens a **Case Record** in the **Case-Memory Service** (durable structured state — the externalised memory `C7` demands). **Triage Agent** classifies category + P1–P4 using the existing taxonomy (`ticket-triage` §2), reading `~~knowledge base` (Guru/Notion) and `~~project tracker` (Atlassian) for known issues, then **writes the triage fields back** to the `~~support platform` (priority, category, owner). **Router** assigns to the right autonomous lane or human queue.

**Flow.** Intake Watcher (reads `~~support platform`/`~~email`) → opens Case Record in Case-Memory → Triage Agent classifies → writes back to `~~support platform` → Router assigns lane.

**(3) Safety + human-in-loop.** If priority resolves to **P1**, or the Triage Agent flags legal / security / churn-risk keywords, the loop **pages on-call** (`~~chat` Slack) and hands over the Case Record link + the classified ticket. Autonomous lanes never run on P1.

**(4) Metrics + thresholds.** Mis-route rate **alert > 5%** (rolling 100 tickets); P1-detection recall **alert < 98%**; intake-to-triage latency **alert > 2 min p90**.

**(5) Why high-impact.** It is the front door — without an autonomous loop and a durable Case Record, none of the other four can run unattended.

**Before → after.** Today: human types `/triage`, gets a draft, is asked "Want me to draft a full response?" (`ticket-triage:96`). After: a ticket lands, is classified, written back, and routed with zero human keystrokes; the Case Record carries context so nothing is re-asked.

---

### Improvement 2 — Grounded Answer + Adversarial Send Gate (replaces `/customer-research` + `/draft-response`)

**(1) Failure mode it closes + evidence.** Confident-but-wrong on stale knowledge — `C2` (Cursor "Sam") and `C1` (Air Canada). This improvement is the anti-hallucination core.

**(2) The multi-agent change.** **Researcher** retrieves a grounded answer from `~~knowledge base`, `~~support platform` history, and `~~CRM` notes, attaching a citation to every factual/policy claim. **Composer** drafts the customer reply. **Grounding Verifier** (adversarial) independently checks each claim: every customer-facing factual or policy statement must resolve to a `~~knowledge base` source whose last-reviewed date is **within 90 days**; any claim that cannot be tied to a fresh source is **stripped or the send is blocked**. Only on a clean pass does the **Sender** post the reply via the `~~support platform` / `~~email` (**write**).

**Flow.** Researcher (reads `~~knowledge base`/`~~support platform`/`~~CRM`) → Composer drafts → **Grounding Verifier gate (can BLOCK)** → Sender posts to `~~support platform`/`~~email`.

**(3) Safety + human-in-loop.** The load-bearing gate is **binary**: a customer-facing factual/policy claim either resolves to a `~~knowledge base` source reviewed within 90 days, or it is stripped/blocked — there is no soft "probably fine" path. A secondary answer-confidence score (calibrated against the gold set at launch, initially **< 0.8**) and any detected policy-edge (refund, contractual promise, legal) also route to a human, who receives the draft + the list of unverifiable claims. The design does not hang on the confidence number; the freshness check does the safety work.

**(4) Metrics + thresholds.** Groundedness (claims with a fresh source) **alert < 98%**; post-hoc hallucination escapes **target = 0, any > 0 pages**; auto-send rate tracked; verifier-block rate **alert > 25%** (signals stale KB).

**(5) Why high-impact.** Sending is the highest-risk autonomous act. The Verifier is what makes "the bot answered" safe: the fabricated Cursor "one-device policy" and Air Canada's wrong fare rule both had **no source** and would be blocked before reaching a customer.

**Before → after.** Today: `/draft-response` drafts and asks "Want me to adjust the tone?" (`draft-response:108`); the human sends. After: Composer drafts → Grounding Verifier gates → Sender sends, or the case is handed to a human with exactly the claims that failed verification.

---

### Improvement 3 — Identity & Authorization Gate before Account/Billing Actions (new, load-bearing)

**(1) Failure mode it closes + evidence.** Identity/auth before account actions (`C6` Scattered Spider / MGM) and fraud / prompt-injection (`C3` Chevy-for-$1).

**(2) The multi-agent change.** **Identity Verifier** confirms the requester against `~~CRM` (HubSpot) + the **identity** provider (verified email / SSO / step-up challenge) before *any* account or **billing** action. **Action Agent** executes scoped writes (refund, plan change, credential reset) — but only from a *structured action plan*, never from raw customer text (this is the prompt-injection firebreak that defeats `C3`). **Authorization Policy Verifier** (adversarial) blocks any action that exceeds the verified identity's authority or a monetary ceiling.

**Flow.** Identity Verifier (reads `~~CRM` + identity provider) → must pass → Action Agent builds structured plan → **Authorization Policy Verifier gate (can BLOCK)** → Action Agent executes billing/account write → logs to `~~CRM`.

**(3) Safety + human-in-loop.** Identity unverified → **no action**, hand to human. Refund/credit **> $200** or **> 1 prior refund in 30 days** → human confirm with the action packet (customer, amount, reason, identity evidence). Anomaly (refund volume spike) → auto-pause all billing writes and page.

**(4) Metrics + thresholds.** Account actions executed without a verified identity **target = 0 (hard gate)**; reversed-action rate **alert > 1%**; refund-volume anomaly **auto-pause at 3× rolling-hour baseline**.

**(5) Why high-impact.** This gate is the difference between "drafts a refund" and "issues a refund." Without it, autonomy is either unsafe (`C6`/`C3`) or impossible (everything stays draft-only). The gate, not the model, is the product.

**Before → after.** Today: no identity step exists; `draft-response` just drafts. After: identity is verified, the action runs within ceilings, and it is logged to `~~CRM` — auditable end to end.

---

### Improvement 4 — Closed-Loop Escalation & Engineering Hand-off (replaces `/customer-escalation`)

**(1) Failure mode it closes + evidence.** Botched hand-off (`C9`: 33% most-frustrated by repeating themselves; 72% call it poor service).

**(2) The multi-agent change.** **Escalation Packager** builds the structured brief (repro, impact, affected accounts) from the Case Record. **Escalation Coordinator** (adversarial cross-check) **blocks** an incomplete packet — missing repro steps or impact assessment cannot be posted. On pass, **Tracker Agent** creates the issue in `~~project tracker` (Atlassian, **write**) and posts to the team `~~chat` (Slack, **write**) — the action `customer-escalation:119` only *offers*. **Follow-up Agent** watches the tracker issue and, when engineering updates status, **updates the customer** via `~~support platform` / `~~email` from the same Case Record — so the customer never re-explains.

**Flow.** Escalation Packager (reads Case Record + `~~support platform`/`~~CRM`) → **Escalation Coordinator gate (can BLOCK incomplete packets)** → Tracker Agent writes `~~project tracker` + posts `~~chat` → Follow-up Agent updates customer via `~~support platform`/`~~email`.

**(3) Safety + human-in-loop.** Engineering SLA breached, or business impact **> $50k ARR affected**, pages the escalation owner with the brief.

**(4) Metrics + thresholds.** Hand-off completeness **target = 100%** (Coordinator-enforced); "customer asked to repeat info" rate **target → 0**; stale-escalation **alert > 24h with no status change**.

**(5) Why high-impact.** Hand-off is where context — and trust — leaks (`C9`). A closed loop with a single Case Record is the direct structural fix.

**Before → after.** Today: `/customer-escalation` builds a packet and asks "Want me to post this in a `~~chat` channel?" (119) and "Want me to set a follow-up reminder?" (121). After: it files, posts, follows up, and closes the loop autonomously; the human is pulled in only on SLA/impact breach.

---

### Improvement 5 — KB Self-Healing + Quality, Multilingual & De-escalation Guardrails (replaces `/kb-article`)

**(1) Failure mode it closes + evidence.** Silent "resolved-but-not" (`C5` Klarna quality regression), multilingual safety (`C8`), de-escalation / brand safety (`C4` DPD), and knowledge drift.

**(2) The multi-agent change.** **KB Author** drafts an article from a resolved Case and, after a dedup check, **creates/updates** it in `~~knowledge base` (Guru/Notion, **write**) — `kb-article:80` only *offers* the dedup check. **Drift Monitor** tracks groundedness and CSAT per intent cluster and files a `~~project tracker` issue when a cluster regresses. **Multilingual Safety Verifier** applies non-English safety checks before any non-English reply ships (`C8`). **Tone Verifier** (adversarial) blocks hostile / off-brand output before send (`C4`).

**Flow.** KB Author (reads resolved Case + `~~knowledge base` for dedup) → **writes** `~~knowledge base`; in parallel Drift Monitor watches metrics → files `~~project tracker` on regression; Multilingual Safety Verifier and Tone Verifier **gate (can BLOCK)** every reply before Improvement 2's Sender ships it.

**(3) Safety + human-in-loop.** CSAT on AI-resolved tickets trailing human-resolved by **> 5 points**, or a reopen-rate spike, or repeated Tone-Verifier blocks → a human gets a **Cluster Quality Report**: the intent cluster, its reopen-rate and CSAT-delta trend, a sample of failed transcripts, and the suspect KB articles to review.

**(4) Metrics + thresholds.** Reopen rate (the "resolved-but-not" canary) **alert > 8%**; CSAT delta vs human **alert > 5 points**; multilingual safety-check pass rate **alert < 99%**; KB staleness (articles past 90-day review) **alert > 10%**.

**(5) Why high-impact.** This is the quality net that stops Klarna's failure (`C5`): it makes "resolved" mean *resolved*, keeps the knowledge the Grounding Verifier (Imp. 2) depends on fresh, and prevents a DPD-style brand incident.

**Before → after.** Today: `/kb-article` asks "Want me to check if a similar article already exists?" (`kb-article:80`). After: the system writes and maintains the KB on its own and continuously measures whether resolutions actually hold.

---

## Connector READ/WRITE coverage map

Proof that the design *acts on* real systems rather than only reading them. Every plugin connector category (CONNECTORS.md) plus the two systems this design must add — **identity** and **billing** — with a concrete READ and a concrete WRITE/ACT op and the owning improvement. Today the plugin does only the READ column; the WRITE column is the autonomy.

| Connector category | READ (exists today) | WRITE / ACT (added) | Owner |
|---|---|---|---|
| `~~support platform` (Intercom) | ticket history, resolutions | set priority/category/owner; **post customer reply**; update status | 1, 2, 4 |
| `~~CRM` (HubSpot) | account, contacts, notes | log action taken; write resolution note | 2, 3, 4 |
| `~~knowledge base` (Guru/Notion) | search docs/policies (source of truth for grounding) | **create/update KB article** | 2, 5 |
| `~~chat` (Slack) | internal discussion, similar reports | **post escalation / page on-call** | 1, 4 |
| `~~email` (MS365) | prior correspondence | **send customer reply / status update** | 1, 2, 4 |
| `~~project tracker` (Atlassian) | existing bugs, eng status | **create issue**; file drift ticket | 4, 5 |
| `~~cloud storage` (MS365) | specs, runbooks, past research (Researcher context) | attach resolution artifacts to the Case Record | 2 |
| **identity** *(added — not in current `.mcp.json`)* | verify email/SSO, step-up challenge | gate account/billing actions | 3 |
| **billing** *(added — not in current `.mcp.json`)* | plan, payment, refund history | **issue refund/credit; change plan** (within ceilings) | 3 |

## The operator end-state: a human watching metrics

The five improvements converge on one on-call dashboard. The human no longer drives tickets; they watch these and act only when a threshold trips:

| Signal | Source improvement | Green | Alert (page) |
|---|---|---|---|
| P1 detection recall | 1 | ≥ 98% | < 98% |
| Mis-route rate | 1 | ≤ 5% | > 5% |
| Answer groundedness | 2 | ≥ 98% | < 98% |
| Hallucination escapes | 2 | 0 | > 0 |
| Actions w/o verified identity | 3 | 0 | > 0 |
| Reversed actions | 3 | ≤ 1% | > 1% |
| Hand-off completeness | 4 | 100% | < 100% |
| Stale escalations | 4 | 0 | > 24h |
| Reopen rate | 5 | ≤ 8% | > 8% |
| CSAT delta vs human | 5 | ≤ 5 pts | > 5 pts |

**On-call model.** One support engineer per shift owns the dashboard; a page fires only on a tripped threshold, an adversarial-verifier block streak, or an anomaly auto-pause. Every autonomous lane has a **kill-switch** that drops it to draft-only without taking the system down — so a regression degrades to the *current* co-pilot behavior rather than to an outage. That graceful-degradation default is the deliberate answer to Klarna (`C5`): autonomy is earned per lane and revocable per lane.
