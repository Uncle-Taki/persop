# Incremental delivery · from synthetic monitoring to supervised purchasing

The audit is complete, implementation has not begun. Maintain a synthetic-only environment with provider access and real sends disabled. The gates are cumulative. Execute each B item in [04](04-REMAINING-WORK.md) as one reviewable change or split storage, policy and integration into linked reviews for L items. Follow exact item dependencies even inside a phase. Done means all item tests pass, evidence includes pins and expected versus actual results, changes have an independent review and a recovery path, and no prior gate regresses.

| Gate and baseline | Prerequisites and ordered work | Deliverable and exit test | Principal risk |
|---|---|---|---|
| M0 · contain effects. Current selector unsafe | Pinned checkout and fake transport. B01 B02 B04 B03 B05 | Isolated inbox, stop precedence, enforced constraints and data-use denial. Replay two buyers, changed offer and revoked authority with zero wrong effects. | False association or stale approvals |
| M1 · trustworthy validation. Split CI topology | M0 for phase signoff. B06 B07 B08 B23 can start independently | One API origin, genuine browser lane, proper pricing controls, reviewed dependency scan. Run isolated pipeline, negative readiness and supported socket runner. | False green or stale image |
| M2 · source continuity. Bounded auto scan | M1. B09 B10 B11 | Explicit source horizon, resumable history and qualified update types. Replay caps, offline gap, delete and flood with all events accounted or affected source frozen. | Missed changes |
| M3 · coherent marketplace. Item writes exist | M2. B12 B13 B25 | Atomic message projection and repair. Reorder edit/delete, crash after every boundary and lose queue copy. Visible state converges once. | Old items resurrected |
| M4 · owner shortlist. Manual interests exist | M3. B18 B19 B24 | Authenticated text preview through explained scoped shortlist. Test current inventory, new ads, incompatible basis and another buyer. No unauthorized reads. | Wrong constraints or unit |
| M5 · supervised inquiries. Templates exist | M4. B14 B15 B16 B17 B20 | Contactability, cancellation, delivery reconciliation and private evidence. Simulate seller opt-out, timeouts, concurrent shutdown and divergent quotes. No cross-buyer change. | Duplicate or uninvited contact |
| M6 · purchasing MVP candidate. No terms ledger | M5. B21 B22 | Exact approval, bounded suggestions and owner outcome. One complete synthetic purchase and one refusal. Stop, expiry, replay and price mutation must deny invalid action. | Implied commitment |
| M7 · production qualification. Scripts only partially rehearsed | M6. B26 B27 B28 | Retention changes, restricted migration job, restore, telemetry and release report. Drill disconnected gateway, restart, recovery and agreed peak load. Live operation requires separate authorization and evidence. | Loss or policy breach |

### Exact next change · M0a / B01

**Goal** — prevent an inbound private answer from being attributed by recency. Leave outbound disabled. Preserve the separately reviewed peer-stop path for B02. Do not treat a held message as consent.

**Prerequisites** — record pins, use a disposable fixture with one synthetic account, one peer, two buyers with current assignments, separate offers, distinct sent prompts and one pending prompt. Seed via test fixtures only. No Telegram credentials. Treat multiple legacy active cases as unresolved.

**Files** — persob/cmd/perso/main.go:214–228, internal/telegram/collector.go:224–243, internal/storage/postgres/conversation_repo.go:299–454, internal/conversation/manager.go:160–223 and adjacent tests (internal paths in persob). Review existing sent ID capture in internal/telegram/outbox.go:102–155. Document any future additive migration and rollback independently.

**Deliverables** — typed inbound envelope with account, peer, message and optional reply target, unique sent-prompt lookup, transaction guard for actor/source/version, dedup receipt, minimal restricted unmatched reason, operator-visible ambiguity count, regression tests and transition note. No need to archive unrelated private bodies.

**Pass** — a valid reply to A while B updated later mutates only A once. Unknown, unsent, ambiguous, stale and unauthorized references mutate neither buyer, offer nor outbox. Duplicate and concurrent deliveries produce one application. If prompt ID is unavailable, hold. Prevent a second active exchange on the same account/peer. If verified stop arrives, never treat it as a normal answer. M0a cannot enable sending.

**Review** — independent reviewer checks actual transaction and mocked transport, revoked-grant interleaving, assignment isolation, replay behavior, log minimization and unchanged external defaults. Require before/after test evidence. Exclude LLM work, negotiation, UI redesign, new Telegram stack, payments and deployment.

### Product thresholds

- **Today’s demo** — synthetic message to visible offer (VAL-010). Extend to a minimal demonstration with confirmed manual catalog intent, explicitly seeded source, correctly ranked offer and fake inquiry. No live claims.
- **Shortest safe path** — keep the catalog and one qualified peer type. Release a read-only shortlist at M4 in a permitted environment. Add only templates, reviewed quotes, manual final action and recorded results through M6. For a functional live MVP require separate permission, real account qualification on consenting test peers, stop drill, minimum retention controls and evidence that all P0/P1 gates hold. Where permission is absent, M6 remains a simulator.
- **Production** — M7 plus signed service objectives, independent release review, restore evidence, permission renewal and monitored pilot. No live release from this audit.
- **Deferred** — B29 requires B05/B19 and content clearance, B30 requires B19 and measured need. B31 is outside Phase 1 with no delivery commitment. No autonomous transactions.
