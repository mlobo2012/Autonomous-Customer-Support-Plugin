# Self-Critique — Round 1 (adversarial pass on v1)

I re-read the v1 draft of `docs/autonomous-cs-improvements.md` as a hostile reviewer trying to fail it against the 12 contract criteria. Real, specific weaknesses found — not cosmetic. Each has a concrete fix applied in v2.

## W1 — `systems-wired-to-connectors` is implied, not proven (HIGH)
v1 names READ and WRITE verbs *inside* each improvement's prose, but a skeptical reader has to hunt for them, and two things are not demonstrably covered:
- **`~~cloud storage`** (MS365) — a real plugin connector category (CONNECTORS.md) — is never mapped.
- **identity** and **billing** are the two systems the autonomous design *adds* beyond the plugin's current connectors, but v1 never states that they are additions, so it looks like I missed that they aren't in `.mcp.json`.
- `~~chat` is shown as WRITE (post) but its READ use (Intake Watcher / research) is not paired.
**Fix (v2):** add a consolidated **Connector READ/WRITE coverage map** table: every plugin category + the two required additions (identity, billing), each with the concrete READ op and WRITE/ACT op and which improvement owns it. Label identity/billing explicitly as "added by this design — not in current `.mcp.json`."

## W2 — Improvement 5's human-hand-off artifact is vague (MEDIUM)
`human-in-loop-explicit` demands "the artifact handed over." Improvements 1–4 name a concrete artifact (Case Record link, draft + unverifiable-claim list, action packet, escalation brief). Improvement 5 only says "human review of that cluster" — no artifact.
**Fix (v2):** specify the artifact: a **Cluster Quality Report** (intent cluster, reopen-rate trend, CSAT delta, sample failed transcripts, the suspect KB articles).

## W3 — Hand-off choreography is described but not sequenced (MEDIUM)
`named-agent-roles-coordination` wants "explicit hand-off / cross-check choreography." v1 names the roles and says who blocks whom, but the *order* of hand-offs is left for the reader to assemble.
**Fix (v2):** add a one-line **flow** (`A → B → [Verifier gate] → C`) to each improvement so the choreography is explicit and the adversarial block point is unambiguous.

## W4 — The 0.8 confidence threshold looks arbitrary (LOW)
Imp. 2 uses "answer-confidence < 0.8" with no basis. A reviewer reads that as a made-up number.
**Fix (v2):** reframe as a **calibrated launch threshold** that is tuned against the gold set, and make clear the *load-bearing* gate is the source-freshness check (binary), not the soft confidence score — so the design does not hang on a magic number.

## W5 — Version label still says "v1 (pre-critique)" (LOW)
Trivial but the `self-critique-iteration` criterion wants a visible v1→v2 transition.
**Fix (v2):** bump header to v2 and add a one-line changelog pointing back to this file.

## Checks that PASSED (no change needed)
- All 5 skills named by file with literal `Want me to…?` / `Offer Next Steps` quotes and read-only verbs + line numbers — `autonomy-gap-grounded` holds.
- 9 failure modes, each carrying a real citation with a name/date/figure (`C1`–`C9`) — `failure-modes-evidenced` holds.
- Exactly 5 improvements, each with the 5 labelled blocks — `five-improvements-structured` holds.
- Grounding Verifier blocks unsourced claims with a 90-day freshness rule, explicitly closing Air Canada (`C1`) and Cursor "Sam" (`C2`) — `verifier-pattern-anti-hallucination` holds.
- Numeric thresholds on every metric + consolidated dashboard + on-call/kill-switch model — `metrics-thresholds-numeric` holds.
- Per-improvement before→after traceable to the real skill it replaces — `autonomy-transformation-explicit` holds.
