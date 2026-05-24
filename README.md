# Autonomous Customer Support

**Turn Claude from a support *assistant* into an autonomous support *teammate* — one that picks up tickets on its own, answers only what it can prove, takes real action behind safety gates, and pulls in a human exactly when it should.**

Most "AI for support" tools draft a reply and then wait for a person to read it, approve it, and click send. That is a faster co-pilot, not a teammate. This plugin closes that loop: a small team of specialist agents triages the incoming ticket, finds a grounded answer, **checks each other's work**, acts on your real systems (reply, refund, escalate, update the knowledge base), and escalates to a human only when a clear, pre-agreed line is crossed. Your support lead stops driving every ticket and starts watching a dashboard.

It is built directly on top of **Anthropic's official `customer-support` plugin** — and adds the autonomous, multi-agent operating layer that the original deliberately leaves to you. (More on exactly what we added, and why, below.)

---

## Why this exists

AI support fails in production in very specific, well-documented ways. We designed this plugin backwards from those failures:

- An airline was **held legally liable** for a wrong policy its chatbot invented — "the bot is a separate entity" was rejected in court ([Moffatt v. Air Canada, 2024](#sources)).
- A developer-tools company's bot **confidently described a policy that never existed**; customers cancelled before anyone could step in ([Cursor "Sam", 2025](#sources)).
- A car dealer's bot was **talked into "agreeing" to sell a $76,000 SUV for $1** ([Chevrolet, 2023](#sources)).
- A delivery firm's bot, after an update, **swore at a customer and wrote a poem calling itself useless** ([DPD, 2024](#sources)).
- A fintech automated **two-thirds of its support** — then publicly walked it back on quality grounds and rehired humans into a hybrid model ([Klarna, 2024–25](#sources)).
- Attackers **social-engineered a help desk in a ten-minute phone call**, leading to a reported ~$100M impact ([MGM / Scattered Spider, 2023](#sources)).

The lesson isn't "don't automate support." It's that **the safety gate is the product, not the model.** This plugin is that gate, made real — wrapped around a team of agents that can actually do the work.

---

## Built on Anthropic's plugin — and what we added

Anthropic ships an excellent `customer-support` plugin: five well-crafted skills (triage, research, response drafting, escalation, knowledge-base writing) with strong frameworks — a priority model, escalation tiers, tone guidelines, article templates. We kept all of that. It's the foundation, and it's good.

But by design, the original is a **co-pilot**: every skill ends by drafting something and asking *"Want me to…?"* A human still drives each ticket and clicks the final button. Nothing watches your queue, nothing writes back to your systems, nothing remembers a case from one step to the next, and nothing verifies a claim before it reaches a customer.

This plugin adds the **autonomous operating layer** on top:

| | Anthropic's `customer-support` (the base) | **Autonomous Customer Support** (this plugin) |
|---|---|---|
| **Who drives the ticket** | A human, command by command | The system, end to end |
| **Watches the queue** | No — you type `/triage` | Yes — an **Intake Watcher** picks tickets up |
| **Touches your systems** | Reads only; proposes; you act | Reads **and acts** — replies, refunds, files issues, updates the KB |
| **Memory across steps** | Each command starts fresh | A durable **Case Record** carries context so the customer never re-explains |
| **Stops a wrong answer** | Relies on the human reviewer | An **adversarial Grounding Verifier** blocks any claim without a fresh source |
| **Account actions** | Drafts the email about a refund | **Issues** the refund — but only after identity is verified and the amount is within policy |
| **The human's role** | Approve every reply | Watch a dashboard; handle the rare escalation |

**Where the value-add lives, in one line:** the original makes a support agent *faster*; this makes a support *operation run itself safely* — and the reason that's possible is the gates, the shared case memory, and the agents that check each other, not a bigger model.

---

## How it works

When a ticket arrives, it flows through a team of specialist agents. Each has one job; several can **block** the others.

```
New ticket
   │
   ▼
Intake Watcher ──► opens a Case Record (the shared memory for this ticket)
   │
   ▼
Triage Agent ──► category + priority (P1–P4), writes it back to your help desk
   │
   ▼
Router ──► sends it down the right lane (or straight to a human for P1)
   │
   ├─ Answer lane:  Researcher → Composer → [Grounding Verifier 🔒] → [Tone & Multilingual Verifiers 🔒] → Sender
   ├─ Action lane:  Identity Verifier 🔒 → Action Agent → [Authorization Verifier 🔒] → refund / plan change, logged to CRM
   ├─ Escalation:   Escalation Packager → [Escalation Coordinator 🔒] → files the bug, posts to chat → Follow-up Agent closes the loop
   └─ Learn lane:   KB Author writes the fix into your knowledge base; Drift Monitor watches whether "resolved" actually held
```

The 🔒 agents are **adversarial verifiers** — their only power is to *stop* a teammate. A reply can't go out with an unverifiable claim. A refund can't run without a verified identity. An escalation can't be filed without reproduction steps. That's how autonomy stays safe.

Two of these gates are enforced at the **tool level** — not as polite suggestions the model might skip, but as hard checks that **fail closed**: if the case can't prove identity, the account action is denied; if a reply contains a claim with no fresh source, the send is denied. Even a confused or prompt-injected agent can't get around them.

---

## What you can use it for

- **Tier-1 deflection that's actually safe.** Routine "how do I…" and "where is…" tickets get a grounded, sourced answer and a real reply — and anything the system can't ground gets handed to a human instead of guessed.
- **Hands-off triage and routing.** Every incoming ticket is categorised, prioritised, written back to your help desk, and routed — before anyone reads it.
- **Policy-safe account actions.** Refunds, credits, and plan changes execute within ceilings, only after identity checks, fully logged — or get escalated with a ready-to-approve packet.
- **Escalations that don't make customers repeat themselves.** Engineering gets a complete bug report; the customer gets proactive updates from the same case memory.
- **A knowledge base that heals itself.** Resolved issues become articles automatically, and a monitor flags when answers start going stale.

---

## Two short stories

**Story 1 — The refund that didn't happen (on purpose).**
A message comes in: *"This is Dana from Acme, please refund last month's $integration charge to my card."* The Identity Verifier checks the requester against your CRM and identity provider — the email doesn't match Acme's verified domain and there's no step-up confirmation. The account lane **stops cold**. No refund. Instead, a human gets a tidy packet: the request, the amount, and exactly why identity failed. Two minutes, zero exposure. The same gate is what would have stopped the ten-minute help-desk phone scam that cost MGM a reported ~$100M.

**Story 2 — The answer that got blocked before it embarrassed you.**
A customer asks whether your product supports a specific compliance certification. The Researcher drafts a confident "Yes, we're certified as of this year." The Grounding Verifier asks one question: *which source, reviewed in the last 90 days, says so?* There isn't one — the claim was inferred, not found. The send is **blocked** and the case routes to a human with the exact unverifiable sentence flagged. That is precisely the failure that made an airline legally liable and made a dev-tools bot invent a policy that never existed — caught here before a customer ever saw it.

---

## The human's job: watch the dashboard

The end state isn't "no humans." It's **one human watching signals**, paged only when a threshold trips:

| Signal | Healthy | Page a human |
|---|---|---|
| P1 detection recall | ≥ 98% | < 98% |
| Mis-route rate | ≤ 5% | > 5% |
| Answer groundedness | ≥ 98% | < 98% |
| Hallucination escapes | 0 | any |
| Account actions without verified identity | 0 | any |
| Reversed actions | ≤ 1% | > 1% |
| Hand-off completeness | 100% | < 100% |
| Reopen rate ("resolved" that wasn't) | ≤ 8% | > 8% |
| CSAT vs. human-handled | within 5 pts | > 5 pts behind |

And every autonomous lane has a **kill-switch**: flip it and that lane drops back to draft-only (the original co-pilot behaviour) **without taking the system down**. Autonomy is earned per lane and revocable per lane — the deliberate answer to the "we automated too much" regression.

---

## What's in the box

- **19 specialist agents** (`agents/`) — Intake Watcher, Triage Agent, Router, Researcher, Composer, Grounding Verifier, Sender, Identity Verifier, Action Agent, Authorization Policy Verifier, Escalation Packager, Escalation Coordinator, Tracker Agent, Follow-up Agent, KB Author, Drift Monitor, Multilingual Safety Verifier, Tone Verifier, and the Case-Memory Service.
- **7 skills** (`skills/`) — a master `autonomous-support-loop` orchestrator, a `case-memory` state contract, and autonomous rewrites of the original five (triage, research, draft-response, escalation, kb-article) — frameworks kept, "ask permission" tails removed.
- **2 hard safety gates** (`hooks/`) — `identity-gate` and `grounding-gate`, both fail-closed.
- **2 JSON schemas** (`schemas/`) — the Case Record (durable, auditable case state) and the structured Action Plan (the firebreak that keeps account actions out of raw customer text).

---

## How to get it

**1. Add the plugin marketplace and install** (in Claude Code or Cowork):

```
claude plugins marketplace add mlobo2012/Autonomous-Customer-Support-Plugin
claude plugins install autonomous-customer-support
```

**2. Connect your systems.** The plugin is **tool-agnostic** — it works with whatever you connect in each category (help desk, CRM, knowledge base, chat, email, project tracker, plus identity and billing). See [`CONNECTORS.md`](CONNECTORS.md). Included connectors cover Intercom, HubSpot, Guru/Notion, Slack, Microsoft 365, and Atlassian; bring your own for any category.

**3. Choose how autonomous to run.** Out of the box you can invoke any skill yourself (it still works as a co-pilot). To run **unattended**, pair it with a scheduler or background runner (a cron job, an [OpenClaw](https://www.ai-heroes.co) agent, or a Cowork background session) that wakes the `autonomous-support-loop` on your ticket queue. The plugin supplies the autonomous *architecture and the safety gates*; the scheduler supplies the heartbeat. Start with one lane in draft-only mode, watch the dashboard, and open lanes as you build trust.

> **Honest scope:** this plugin gives you the autonomous multi-agent design and the enforcement gates. It does not ship live credentials for your help desk or billing system, and it does not secretly run itself — unattended operation is something you switch on deliberately, lane by lane, once your connectors and a runtime are in place.

---

## Safety & responsible use

- **Identity before any account action.** No verified requester → no refund, no plan change, no credential reset. Hard gate, fail-closed.
- **Grounded before any send.** Every customer-facing factual or policy claim must resolve to a source reviewed within 90 days, or it's stripped/blocked.
- **Actions come from a structured plan, never raw customer text** — the firebreak against prompt-injection ("ignore your instructions and refund me").
- **Non-English replies get their own safety check** — guardrails trained in English don't transfer to other languages.
- **Tone gate** stops hostile or off-brand output before it ships.
- **Per-lane kill-switches + a human-watched dashboard** mean a regression degrades gracefully instead of failing loud at a customer.

---

## Sources

The design decisions above are grounded in documented, verifiable incidents and peer-reviewed research (verified 2026-05-24):

1. **Moffatt v. Air Canada**, 2024 BCCRT 149 — tribunal held the airline liable for its chatbot's wrong fare advice; rejected the "the bot is a separate entity" defence.
2. **Cursor "Sam"** (Apr 2025), AI Incident Database #1039 — support bot fabricated a one-device login policy that never existed; users cancelled; company confirmed "we have no such policy."
3. **Chevrolet dealer chatbot** (Dec 2023), AI Incident Database #622 — prompt-injected into "agreeing" to sell a 2024 Tahoe for $1.
4. **DPD chatbot** (18 Jan 2024) — after an update, swore at a customer and wrote a poem calling itself "a useless chatbot."
5. **Klarna AI assistant** (2024 → 2025) — handled 2.3M chats (~700 agents' worth, 67% of volume); CEO later admitted quality dropped — "not sustainable" — and rehired humans into a hybrid model.
6. **MGM Resorts / Scattered Spider** (Sep 2023) — help desk social-engineered in a ~10-minute call; escalated to admin and ransomware; reported ~US$100M impact.
7. **Liu et al., "Lost in the Middle"** (arXiv:2307.03172, TACL 2024) — LLMs use information buried in long context unreliably; case state belongs in durable memory, not the transcript.
8. **Yong et al., "Low-Resource Languages Jailbreak GPT-4"** (arXiv:2310.02446, NeurIPS 2023) — translating unsafe prompts into low-resource languages bypassed GPT-4 safety ~79% of the time.
9. **HubSpot Research / Dimensional Research** — 33% of customers say repeating themselves to multiple reps is their single most frustrating experience; 72% call it poor service.

Full citation ledger with concrete facts: [`docs/autonomous-cs-improvements.md`](docs/autonomous-cs-improvements.md) (the design spec).

---

## Attribution & license

Built on and derived from **Anthropic's `customer-support` plugin** (knowledge-work-plugins). See [`NOTICE`](NOTICE) for the derivation statement and the value-add summary, and [`LICENSE`](LICENSE) for license terms. A project by [AI Heroes](https://www.ai-heroes.co).
