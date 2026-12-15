# Stage 1 audit progress

## 2026-12-15 · Baseline

- Repository [Uncle-Taki/persop](https://github.com/Uncle-Taki/persop), default branch `main`, remote HEAD `c156317245fc1934e0a58ab30c615fe66c2f4aca`. GitHub repository, branch and tree endpoints verified.
- Scratch initially contained no project checkout or project changes. Audit working directory is `/workspace/scratch/bffb65dd6f11/persop`. Direct Git access encountered a certificate failure. Local checkout and status are pending.
- Selected `docs/audit/2026-12-15-stage-1/` because the parent already carries a historical `audit/2026-11-14/`.
- persob: `9114dd48ad5d8ee0ef8ccff49237d8064f82d3aa`.
- persof: `3b48d3e12970fec92f6a710583778669dacc79c7`.
- Scope includes parent orchestration and both pinned source repositories. Sibling branches will be triaged by history and scope. Live Telegram, external AI and existing databases are excluded from execution.
- Completed parent tree inventory (138 entries, complete response), README and submodule declaration.
- Next action is to materialize the exact pins, then record Git status and inventory services, tests and dependencies.

## Checkout checkpoint

- Read-only Git clone succeeded through the workspace proxy CA. Clean initial `main...origin/main` matches GitHub's SHA. Working checkout is `/workspace/scratch/bffb65dd6f11/persop-source`; both pin trees are visible through GitHub and local checkout is in progress.
- Reviewed parent Compose service list, Makefile, implementation/report headings and recent history. Most sibling heads are already ancestors of current main. Two older branches retain divergent commits and will be triaged.
- Next action is to trace backend entry points and frontend live wiring, then run offline validation.

## Source wiring and first validation

- Checked out both exact child commits in detached HEAD, with clean submodule worktrees. Audited parent main; current child pins are also the fetched child mains. Reviewed current entry points, router, live/demo split, worker, Telegram collector, history and outbox, conversation manager, PostgreSQL migrations and MongoDB indexes.
- Confirmed healthcare catalog interests feed source-scoped offer matching; seller contact drafts pass through administrator approval and seller consent. Runtime seller intake is deterministic. AI enrichment is a separate worker path activated by configuration and source permission.
- First pass identified CI browser proxy divergence, seller-only reply routing and inconsistent history page exhaustion. See the findings file as it is written.
- Ran ten Python operator tests, OpenAPI byte comparison, manifest YAML parsing, TypeScript and Vite build, and generated-schema comparison. All passed within their respective scopes. Initial browser run used a network namespace whose loopback was down; an isolated namespace with loopback enabled is now being used. Go dependencies are available and backend checks are in progress.
- Next action is to finish the structured evidence, then reconcile test results and document integration limits.

## Isolated validation and findings reconciliation

- Downloaded only verification tooling into separate scratch. Built Go commands, ran Go vet, frontend checks, binary/schema comparison, five Compose validations, advisory scans and a targeted race run. Full commands and outcomes in [08-VALIDATION-REPORT.md](08-VALIDATION-REPORT.md).
- Isolated network namespace admitted only loopback. Fresh database directories hosted PostgreSQL 17.12, Redis 7.0.15 and MongoDB 7.0.28. Browser used explicit mock Telegram, outreach disabled and API port 3000 to match the pinned test proxy.
- Main Go suite recorded 636 pass events and environment-blocked Unix socket tests. Tagged run recorded 101 pass events, two analytics fixture mismatches and the Unix socket failure. Mock browser fixtures reported 29 passes. Server-backed lane reported 7 passes and 3 test assertion failures. Synthetic Telegram-to-browser display, SQL migrations and two targeted race packages passed.
- Confirmed stranded consent queue after pause/resume with the real manager/repository on a fresh database. Rejected the early repeat-seller draft hypothesis after checking the terminal update and verifying the replacement draft. Captured current Go advisories without exploit testing.
- Wrote architecture, workflow, component map, evidence register, findings, validation report, summary and Astra entry document.
- Next action is final link/evidence and Git preservation verification.

## Final discovery checkpoint · complete with limitations

- Verified all nine requested Markdown files (eight reports plus this checkpoint), 84 relative references, evidence and finding identifiers and six Mermaid diagrams. The register contains 33 records and 19 candidate findings. The validation report has 16 command/outcome entries.
- Confirmed parent HEAD `c156317245fc1934e0a58ab30c615fe66c2f4aca`, backend `9114dd48ad5d8ee0ef8ccff49237d8064f82d3aa`, frontend `3b48d3e12970fec92f6a710583778669dacc79c7`. Parent staged and unstaged tracked diffs are empty. Both child worktrees are clean. The only new non-ignored paths are this dated audit packet. No commits, merges or pushes were made.
- Remaining uncertainties are the live Telegram account/session and peer access, operational reply attribution with permitted data, live provider/terms/retention applicability, exact image/platform validation, production incident exposure and load. Unix socket test restrictions and failed fixture assertions remain explicitly identified.
- Next independent action is to open [13-ASTRA-HANDOFF.md](13-ASTRA-HANDOFF.md) and follow its targeted review sequence. Stage 1 is closed.
