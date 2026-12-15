# Implementation backlog · purchasing only

Read in execution order. Stable B numbers are identifiers, not sequencing. Prerequisites are B suffixes. P0 blocks real effects immediately. P1 gates a supervised MVP. P2 gates production. P3 optional. P4 excluded. XS is a local edit, S a small contract or test, M one bounded workflow, L cross-boundary work, XL separate initiative. All changes are proposals. Use synthetic fixtures and a fake transport until the independent release gates in 06. Paths use the aliases and precise ranges in [11](11-EVIDENCE-REGISTER.md). B05 is a standing restriction from day one. No external effects while building its enforcement.

## B01 · Correlate private answers

P0 · Risk · L · order 1 · requires - · SEC-001 · EVD-011, EVD-012, EVD-013, EVD-038, EVD-041

**Scope** — cmd/perso/main.go, conversation_repo, manager. Latest active seller row wins even before delivery. Two buyers can receive each other's answers and a shared offer can change.

**Change** — Require exact sent prompt, account, peer, reply ID and live grant in the write transaction. Quarantine ambiguity. Limit to one active exchange per peer.

**Tests and acceptance** — Two buyers, reversed replies, unknown ID, pre-send, revoked grant and replay. Only correct thread changes once.

**Trade-off** — Manual triage costs operator time. A latest-row tie breaker cannot prove intent.

## B02 · Honor stop outside active threads

P0 · Defect · M · order 2 · requires - · SEC-005 · EVD-038, EVD-010

**Scope** — collector, main, manager, seller_profile_repo. Paused or closed thread → no selector result → explicit stop ignored. Later outreach may resume.

**Change** — Record recognized peer stop before routing with verified identity. Atomically suppress peer work across buyers and cover missing FromID safely.

**Tests and acceptance** — Pause, stop, resume, reopen and duplicate stop with fake sender. Zero subsequent sends. No unrelated DM body retained.

**Trade-off** — Conservative suppression may block legitimate requests. Manual release requires renewed permission.

## B04 · Enforce buyer constraints

P0 · Defect · M · order 3 · requires - · BUG-005 · EVD-035, EVD-015, EVD-014

**Scope** — policy/eligibility.go, interest handler, worker. Required attributes persist but are ignored. Integer division accepts excess rials. Missing price fails a cap and prevents a price question. A match can misrepresent buyer intent.

**Change** — Define typed allowed fields, explicit basis and exact rial comparisons with checked arithmetic. Reject unsupported keys. Separate unknown review from eligible and excluded.

**Tests and acceptance** — VAL-018 mismatches must fail. Test 1000/1001, pack vs unit, unknowns, overflow, and same decision for draft and match.

**Trade-off** — Strict policy lowers recall. Manual review retains uncertain leads without contact.

## B03 · Revalidate before effects

P0 · Risk · L · order 4 · requires 04 · SEC-006 · EVD-037, EVD-010, EVD-013

**Scope** — conversation_repo, outbox, policy. After approval, expiry, deletion, price change or a new cooldown can leave the old queue eligible. A seller could be contacted for obsolete terms.

**Change** — Bind approval to immutable revision, recipient, policy, purpose and deadline. Recheck listing, buyer, consent stage, source, stop and budget at dispatch and intake. Cancel stale work.

**Tests and acceptance** — Retire, edit, lower cap, deactivate, revoke and pause before claim. No transport call. Changed terms need fresh approval.

**Trade-off** — Short-lived approvals alone leave a stale window. Rechecks add reads.

## B05 · Gate content use and contact

P0 · Risk · M · order 5 · requires - · SEC-002 · EVD-019, EVD-032, EVD-043, EVD-046

**Scope** — config, collector, worker, llm, compose. Source permission alone cannot evidence allowed reuse or individual consent. Raw prompts, responses and error details can leave storage boundaries.

**Change** — Keep external processing and outreach off. Require approved source-purpose register, retention and contact basis before real data. Deny missing or revoked permissions and redact provider errors.

**Tests and acceptance** — Synthetic denied, revoked and allowed fixtures with stub HTTP. Zero denied calls or sensitive log markers. Document platform review before activation.

**Trade-off** — Offline synthetic-only mode limits recall but avoids assuming permission. Local inference alone does not resolve terms.

## B06 · Unify API origin

P1 · Defect · S · order 6 · requires - · TEST-001 · EVD-024, EVD-042

**Scope** — integration.yml, playwright.config.ts, vite.config.ts. 8080 readiness and forced 3000 target split browser from API. Exhausted loop continues and obscures cause.

**Change** — Set one target consumed by both checks and dev server. Fail on timeout and verify proxied health.

**Tests and acceptance** — Boot actual CI topology with isolated backend. Direct and proxied ready agree. Wrong target fails before suite.

**Trade-off** — Forcing server to 3000 works locally but duplicates configuration.

## B07 · Repair live assertions

P1 · Defect · S · order 7 · requires 06 · TEST-002 · EVD-030, EVD-024

**Scope** — F/tests/accounts.spec.ts, workspace.spec.ts. Ambiguous status, changing bookmark filter and case assumptions obscure real regressions.

**Change** — Scope status, use stable row identity and verify agreed localized source label. Separate preview selection.

**Tests and acceptance** — Run all server tests with mock Telegram, record selected and skipped counts. No unexpected skips or failures.

**Trade-off** — Relaxing every text check loses product coverage.

## B08 · Restore statistics contract

P1 · Defect · S · order 8 · requires 06 · TEST-003 · EVD-030, EVD-044

**Scope** — audit/release_test.go, analytics/engine.go. Unknown basis fixtures yield zero samples so expiration assertions lack a valid control.

**Change** — Specify known basis on test rows and keep independent unknown-basis exclusion.

**Tests and acceptance** — Run both tagged statistics tests plus active, expired and unknown controls. Assert sample IDs or exact values.

**Trade-off** — Counting unknown units would distort medians.

## B23 · Rebuild scanned dependencies

P1 · Risk · S · order 9 · requires - · SEC-004 · EVD-031

**Scope** — B/go.mod, go.sum, Dockerfiles, release.yml. Five symbol paths in Stage 1 scan. Runtime reachability unknown. Release assurance is incomplete.

**Change** — Select supported patched toolchain and modules verified against current advisories. Align images and CI, retain build manifest.

**Tests and acceptance** — Repeat scan on source and built binary, compare five IDs and regression suite. Resolve or document independently reviewed nonapplicability before release.

**Trade-off** — Pinning without rebuilding leaves old images deployed.

## B09 · Prove history coverage

P1 · Defect · M · order 10 · requires - · TG-001 · EVD-007, EVD-040, EVD-042

**Scope** — telegram/sync.go, telegram_source_repo, crawl_test. With checkpoint 10, newest 160 and limit 50, IDs 160–111 can mark complete and skip 11–110. A full default page can instead stall repeatedly.

**Change** — Persist contiguous boundary and resumable offset. Finish on proven boundary or exhaustion. Require advancing offsets including service events. Declare initial horizon.

**Tests and acceptance** — Stub 0/1/50/100/150, short nonterminal, service-only, restart and flood. No skipped checkpoint and eventual catch-up under finite load.

**Trade-off** — A larger cap delays failure. Continuation state adds migration work.

## B10 · Separate skip from ingest failure

P1 · Defect · M · order 11 · requires 09 · TG-004 · EVD-040, EVD-006

**Scope** — telegram/collector.go, sync.go. Registry error → fallback or legacy error → nil. Adapt failure also returns nil. A scan may acknowledge unseen input.

**Change** — Return typed skip, durable quarantine or retry. Propagate transient lookup and conversion failures. No fallback on registry error.

**Tests and acceptance** — Inject registry, adapter and legacy failures mid-page. No cursor advance until durable outcome. Intentional exclusions remain skipped.

**Trade-off** — Blocking a page on poison data requires a review queue.

## B11 · Recover supported updates

P1 · Gap · L · order 12 · requires 10 · TG-002 · EVD-005, EVD-006, EVD-008, EVD-046

**Scope** — telegram/collector.go, crawl.go, gateway. Direct dispatcher and overlap cannot certify missing offline edits or deletes. Stale listings survive disconnection.

**Change** — Persist per-account and channel update positions via compatible gotd manager. Mark gaps, reconcile, suspend stale actions. Explicitly exclude unqualified peers.

**Tests and acceptance** — Simulate restart, missing ranges, long gap, delete, linked discussion and revoked source. Recover or visibly block.

**Trade-off** — Restrict pilot to qualified supergroups if general delete attribution is unavailable.

## B12 · Invalidate stale listings and matches

P1 · Defect · M · order 13 · requires 10 · BUG-006 · EVD-036, EVD-027, EVD-039

**Scope** — worker/processor.go, offer_repo, match_result_repo. Seller edit with zero products skips both branches and marks processed. Expired offers can still join matches while assignment remains.

**Change** — Move ambiguous revision to review, withdraw old active items, invalidate matches and drafts. Require live match version on reads.

**Tests and acceptance** — Replay VAL-018 sequence on one ID, delete and reprice. No old active match, contact or ranking. Preserve prior evidence.

**Trade-off** — Blind deletion loses valid uncertain ads. Review adds workload.

## B13 · Fence revision completion

P1 · Risk · L · order 14 · requires 12 · BUG-002 · EVD-018, EVD-027, EVD-039

**Scope** — mongodb/messages_repo, worker, postgres/offer_repo. Old job may mark newer raw processed. Per-item lock protects existing items only. A late older unseen item can appear after retirement.

**Change** — Condition completion on dispatch hash. Use SQL message watermark and one transaction for items, retirement, matches and draft intents. Resolve equal-time conflicts explicitly.

**Tests and acceptance** — Interleave v2 before v1 including new key, crash mid-write and replay. Only latest complete result visible, one intent.

**Trade-off** — A distributed transaction is unnecessary. One-message locks serialize hot ads.

## B25 · Reconcile durable work

P1 · Risk · M · order 15 · requires 13 · DB-001 · EVD-018, EVD-021, EVD-023, EVD-045

**Scope** — queue/consumer.go, collector, reextract, monitor.py. Dispatch recovery covers pending publication but loss after marked dispatch can leave pending raw without work. DLQ contains original data.

**Change** — Reconcile aged raw revisions against committed SQL watermark and queue. Bound retries and expose dead letters with audited replay.

**Tests and acceptance** — Drop synthetic stream after mark, crash before ACK, restart. Converge once or alert with reason. No duplicate action.

**Trade-off** — Periodic reconciliation adds reads but avoids a new broker.

## B18 · Capture owner request

P1 · Gap · M · order 16 · requires 04 · ARCH-001 · EVD-004, EVD-014, EVD-015, EVD-035

**Scope** — F/LiveApp, interest handler, interest_repo. Owner needs catalog UUID. Classified buyer text never creates a requirement. Same user/product upsert can replace previous intent.

**Change** — Add authenticated Persian text preview, clarify product, quantity, units, location and deadline. Confirm version before activation. Keep catalog shortcut.

**Tests and acceptance** — Ambiguous two-product input, edits, duplicate submit and another user. Exactly one confirmed version, no automatic activation from group text.

**Trade-off** — Guided form plus rule parser suffices. Open-ended model adds uncertainty.

## B19 · Compare compatible opportunities

P1 · Risk · M · order 17 · requires 08 13 18 · BUY-001 · EVD-016, EVD-035, EVD-044

**Scope** — analytics/engine.go, scorer, offer handler, F/LiveApp. Fallback basis groups can mix pack sizes and choose ties inconsistently. A median alone cannot convey compatibility. Ranked cards lack requirement-specific rationale.

**Change** — Return comparable cohort key, sample size and evidence. Rank eligible current items only, flag unknowns, explain alternatives and notify in owner inbox.

**Tests and acceptance** — Two pack sizes, mixed currencies, tied cohorts, expired edits, new requirement over old offers. Deterministic shortlist or abstention.

**Trade-off** — Manual shortlist is safer than an incompatible median.

## B24 · Unify access decisions

P1 · Risk · M · order 18 · requires 01 03 · SEC-003 · EVD-003, EVD-020, EVD-038, EVD-039

**Scope** — identity, shared_source_repo, conversation_repo, offer handler. GetByIDForUser joins assignment while other paths require active source. Disabled source history visibility is unresolved.

**Change** — Define live versus archive policy. Check workspace, active role and source consistently on reads, writes and queued tasks. Audit admin reads.

**Tests and acceptance** — Buyer A/B, removed assignment, paused source, disabled account, legacy provenance. Reject or explicitly classify archive access.

**Trade-off** — Historical access by exception adds policy work.

## B14 · Qualify contactable sellers

P1 · Risk · S · order 19 · requires 03 05 · TG-003 · EVD-005, EVD-009, EVD-010, EVD-022

**Scope** — telegram/adapter.go, outbox, worker. Broadcast or anonymous identity and absent hash may leave an offer readable but impossible to contact.

**Change** — Distinguish display-only, authorized user and unavailable peer. Recheck peer binding and permitted contact before queuing.

**Tests and acceptance** — Use anonymous, channel, missing hash and valid synthetic users. Only eligible peer reaches fake transport.

**Trade-off** — Never infer seller from username. Display-only reduces reach.

## B15 · Reconcile prompt delivery

P1 · Defect · M · order 20 · requires 01 02 03 · BUG-003 · EVD-012, EVD-013, EVD-029, EVD-041

**Scope** — conversation/manager.go, conversation_repo, outbox. Pause cancels pending row. Resume saves empty text. Failed third attempt also strands waiting. Premature answers can enqueue extra questions.

**Change** — Track pending, sent, uncertain and exhausted. Recreate only provably unsent authorized action once. Review uncertain sends.

**Tests and acceptance** — Pause before and after send, repeated resume, failed third attempt, restart after RPC. Exactly one eligible prompt or explicit review.

**Trade-off** — Automatic resend after uncertain delivery risks duplicate contact.

## B16 · Align cancellation control

P1 · Defect · S · order 21 · requires 15 · BUG-004 · EVD-033, EVD-012

**Scope** — F/LiveApp, conversation/state_machine.go. UI Close during consent requests an illegal completed transition. Operator cannot reliably end contact.

**Change** — Expose only valid actions and a cancellation without implied success. Cancel queued work atomically.

**Tests and acceptance** — UI/API state matrix and concurrent cancel. No dispatch after effective cancellation.

**Trade-off** — Hiding Close alone removes operator control.

## B17 · Bound dispatch contention

P1 · Risk · L · order 22 · requires 15 · PERF-001 · EVD-025, EVD-014, EVD-045

**Scope** — outbox, conversation_repo. Outbox then conversation locks invert pause order. RPC holds transaction up to its call deadline. Deadlock or ambiguous delivery can delay stop.

**Change** — Use consistent ordering, short claim with generation and stable action ID. Serialize final policy check and start per peer. Reconcile unknown results.

**Tests and acceptance** — Slow fake transport with concurrent pause, revoke and worker crash. No lock cycle or duplicate effect. In-flight boundary recorded.

**Trade-off** — Keeping ordered transaction across RPC is simpler but consumes pool capacity.

## B20 · Record verification evidence

P1 · Gap · M · order 23 · requires 14 16 17 19 · BUY-002 · EVD-012, EVD-013, EVD-037

**Scope** — manager, conversation_repo, owner UI. Seller answers update shared offer columns. A private statement is neither independent proof nor necessarily public pricing.

**Change** — Store scoped claims separately with provenance, unresolved fields and human evidence review. Add approved availability question. Require review of conflicting data.

**Tests and acceptance** — Two buyers and divergent quotes, stale evidence, unavailable product. No private overwrite or verified label without reviewer.

**Trade-off** — Manual checks delay decisions but avoid unsupported assurance.

## B21 · Authorize exact decisions

P1 · Gap · L · order 24 · requires 20 · BUY-003 · EVD-003, EVD-012, EVD-017, EVD-037

**Scope** — identity, policy, SQL actions, owner UI. Contact approval cannot authorize a commitment or sensitive field. No granular approval ledger or central emergency halt.

**Change** — Add owner-only one-use digest approval for exact terms or disclosure with expiry, revocation, audit and global stop. Keep payments external and disabled.

**Tests and acceptance** — Reject changed bytes, wrong actor, replay, expiry, racing stop and restart. At most one accepted action. No payment tool.

**Trade-off** — Manual handoff keeps binding acts outside the system with lower risk.

## B22 · Bound negotiation and record result

P1 · Gap · M · order 25 · requires 21 · BUY-004 · EVD-012, EVD-017, EVD-035

**Scope** — conversation, policy, SQL quotes, F/LiveApp. No counteroffer lifecycle or purchase result. Completed intake does not mean bought.

**Change** — Version seller quote, compute nonbinding counter within limits, require review, cap rounds and capture owner-reported outcome or abandonment.

**Tests and acceptance** — Replay a two-seller synthetic purchase and decline. Over-cap blocked, changed quote invalidates approval, one final outcome.

**Trade-off** — Templates reduce language flexibility and keep meaning reviewable.

## B26 · Align retention changes

P2 · Risk · M · order 26 · requires 25 · DB-002 · EVD-017, EVD-018

**Scope** — mongodb/client.go, outbox, backup.py, queue. Existing expiry survives policy switch to zero. Queue and backups can retain independent copies.

**Change** — Define prospective vs retroactive semantics, preview TTL changes and coordinate purge across queues, logs, claims and backups.

**Tests and acceptance** — Disposable positive→zero and extension fixtures, restored backup. Confirm expiry policy and pending-work protection.

**Trade-off** — Retroactive rewrites are costly. Never assume zero reverses TTL.

## B27 · Separate startup duties

P2 · Debt · M · order 27 · requires 25 · ARCH-002 · EVD-002, EVD-017, EVD-026, EVD-045

**Scope** — cmd/perso, compose, migrations, gateway. Runtime DDL and authorized-only maintenance couple database privileges and cleanup to service health.

**Change** — Make migration a release job with checksum and compatibility gates. Use least-privilege runtime and independent scheduled maintenance.

**Tests and acceptance** — Boot with restricted role, mismatched schema and disconnected gateway. Maintenance still runs. Upgrade and rollback rehearsal.

**Trade-off** — A release job adds orchestration but removes runtime DDL.

## B28 · Prove recovery and rollout

P2 · Gap · L · order 28 · requires 22 23 24 26 27 · OPS-001 · EVD-021, EVD-023, EVD-026, EVD-045

**Scope** — scripts, compose, gateway, identity. No current container, real account, restore or sustained-load qualification. Unjoined stats work and unbounded ranked queries may saturate stores.

**Change** — Bound/coalesce calculations, measure backlog and percentiles, alert on gaps, stop and uncertain sends. Rehearse restore, key rotation and shutdown with one gateway.

**Tests and acceptance** — Isolated restore and loss drill plus load and SIGTERM. Require owner-approved service objectives, zero duplicate sends, signed separate authorized pilot results before release.

**Trade-off** — Keep current stack pending measurements. More replicas complicate session ownership.

## B29 · Qualify optional enrichment

P3 · Risk · M · order 29 · requires 05 19 · AI-001 · EVD-019, EVD-043, EVD-046

**Scope** — llm/security.go, adapters, worker. Substring proof cannot bind amount to item. Logical quota hides retry cost. Content can distort scores.

**Change** — Require field-level evidence parsing, versioned prompts, per-attempt budget and labeled evaluation before enabling any model. Abstain on conflict.

**Tests and acceptance** — Synthetic Persian corpus with conflicting units and injected instructions. Zero policy actions or budget escapes. Compare accuracy and cost with rules.

**Trade-off** — Stay rules-only unless measured gains and permitted use justify expense.

## B30 · Remove redundant matching work

P3 · Debt · S · order 30 · requires 19 · PERF-002 · EVD-014, EVD-016, EVD-045

**Scope** — worker/processor.go, offer handler. Duplicated predicate and interest reads raise work per item. Ranked API fetches full candidates.

**Change** — Use one snapshot for draft and match computation, retain final grant recheck. Profile bounded SQL shortlist against exact reference.

**Tests and acceptance** — Trace query counts, compare complete ranking including ties and verify revoked grants still block.

**Trade-off** — Premature top-K truncation changes correctness.

## B31 · Keep selling separate

P4 · Deferred · XL · order 31 · requires 28 · SCOPE-001 · EVD-017, EVD-028

**Scope** — future product boundary. Selling has no approved workflow and would expand authority.

**Change** — Exclude selling, publishing and inventory. Require separate product decision and permission design before any future work.

**Tests and acceptance** — Phase 1 acceptance contains no seller-side command or financial executor.

**Trade-off** — Avoid unused abstractions now.
