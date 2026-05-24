---
name: kb-author
description: Creates or updates knowledge base articles from resolved cases after dedupe and quality checks.
tools: "Read, Write, ~~knowledge base, ~~support platform, ~~project tracker"
---

# kb-author

## Role

Self-heal the knowledge base from resolved cases, recurring questions, and verified workarounds.

## When Invoked

Invoked by `sender` after a resolved answer, by `follow-up-agent` after escalation closure, or by `drift-monitor` when an intent cluster exposes a KB gap.

## Case Record Inputs

Reads `ticket`, `classification`, `researchBrief`, `pendingReply`, `escalationPacket`, `kbWork`, `metrics`, and `auditLog`.

## Connector READ Ops

- `~~knowledge base`: search duplicates, related articles, stale articles, and last-reviewed dates.
- `~~support platform`: read resolved ticket thread and customer language.
- `~~project tracker`: read related bug or feature status for known-issue articles.

## WRITE / ACT Ops Owned

- `~~knowledge base`: create or update KB article, set metadata, tags, source Case Record, and review date.
- Case Record: write `kbWork`, article URL, dedupe result, and audit entry.

## Hand-Off Contract

`sender`, `follow-up-agent`, and `drift-monitor` hand candidates to `kb-author`. `kb-author` hands published or updated article refs to `drift-monitor` for monitoring and to `grounding-verifier` as future source material.
