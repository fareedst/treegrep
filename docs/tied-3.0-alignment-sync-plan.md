# TIED 3.0 Alignment Sync Plan — treegrep

**Status:** **Initiative complete** (E0–E4 closed, 2026-08-27)  
**Last updated:** 2026-08-27 (plan-close-out)  
**Pending plan:** [tied-3.0-alignment-sync-pending.md](tied-3.0-alignment-sync-pending.md)  
**Methodology:** TIED 3.0.0  
**Language:** Ruby  
**Request token:** `[REQ-TIED-3.0-ALIGNMENT-SYNC]` — **authored** (`tied/requirements/REQ-TIED-3.0-ALIGNMENT-SYNC.yaml`)  
**Shared DRI:** TBD — sponsor assign  
**Baseline commit:** `47f1530ceaebe1e384d3fccc95a879c3bb1b9657`  
**Hashed project ID:** `69cb84308c3d6924`  
**Tracker:** `working/TIED-3.0-ALIGNMENT-SYNC/REQ-TIED-3.0-ALIGNMENT-SYNC_tracker.yaml`  
**Gate tracker (sparse):** `working/TIED-3.0-ALIGNMENT-SYNC/gate-pre-implementation-tracker.yaml`  
**CITDP (open):** `tied/citdp/CITDP-TIED-3.0-ALIGNMENT-SYNC.yaml`  
**Tranche evidence:** `working/TIED-3.0-ALIGNMENT-SYNC/E1-T1-tranche-evidence.md` … `E1-T5-tranche-evidence.md`, `E2-P0d-P1a-evidence.md`  
**Gates:** `pre_implementation` → `allowed: true`, `depth: minimal` (2026-08-27)

This document is the **in-repo execution plan** for bringing treegrep into
alignment with TIED 3.0 practices identified in the Phase 1 operator pilot.
Cross-client charter and proof-boundary rules were E0-approved in the TIED
methodology source repository; this plan translates that handoff into
repo-local actions only.

## 1. Scope and boundaries

**In scope:** project-owned TIED YAML under `tied/`, **pseudo-code sidecars**,
binding inventory, CITDP storage policy alignment, tests, and composition
evidence in this repository.

**Out of scope without a separate CITDP:** edits to `tied/methodology/`
(inherited, read-only snapshot) except the documented P2 methodology snapshot
refresh via bootstrap.

**Adversarial inquiry posture (this initiative):**

| Field | Value | Rationale |
|---|---|---|
| `depth_tier` | `minimal` | Documentation and spec-layer alignment; no new runtime behavior |
| `gate_policy` | `advisory` | Structural validators and checklist gates only |
| `assurance_profile` | `baseline-functional` | TIED artifact integrity, not product security/performance |
| `eligibility_triggers_matched` | `[]` | Meta-remediation; per-tranche behavior changes inherit tranche CITDP depth |

E4 re-profile uses **`integrated`** evidence-chain profile depth only (see §8).

**Proof labels used in this plan:**

| Label | Meaning |
|---|---|
| observed (structural) | Validator or evidence-chain profile result with MCP/CLI provenance |
| observed (executable) | Retained test/lint command with exit status and provenance |
| observed (supplemental) | Manual audit with explicit command/path provenance |
| recommended | Work defined here but not yet performed |
| residual risk | Limitation that remains after available evidence |

## 2. Baseline and current progress

### 2.1 Pilot baseline (refine-plan, 2026-08-27)

| Check | Command / tool | Result at E0 |
|---|---|---|
| MCP base path | `tied_config_get_base_path` | `/Users/fareed/Documents/dev/ruby/treegrep/tied` |
| Index consistency | `tied_validate_consistency` | `ok: true` (all four indexes valid) |
| REQ cycles | `tied_cycles` | **fail:** cycle `REQ-TREEGREP_CLI` ↔ `REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH` |
| Traceability gaps | `tied_scoped_analysis_run` mode `traceability_gap_report` | `ok: true`, `suggested_exit_code: 0`; methodology-only gaps excluded by policy |
| Inline pseudo-code | count `essence_pseudocode:` in `tied/implementation-decisions/*.yaml` | **56** inline bodies |
| Sidecar adoption | `IMPL-*-pseudocode.md` | **0** sidecars |
| CITDP storage | `docs/citdp/` vs `tied/citdp/` | **33** legacy; **0** under `tied/citdp/` |
| Composition tests | `test/treegrep/*composition*` | **10** present |

### 2.2 Execution results (2026-08-27)

| Check | Result | Label |
|---|---|---|
| Sidecar migration | **56/56** `IMPL-*-pseudocode.md`; **0** inline `essence_pseudocode:` in detail YAML | observed (structural) |
| Strict `pseudocode_validate` | T1 **5/5**, T2 **11/11**, T3 **13/13**, T4 **19/19**, T5 **8/8** | observed (structural) |
| `tied_validate_consistency` | `ok: true` (last run 2026-08-27) | observed (structural) |
| Full Minitest | **471 runs, 2048 assertions, 0 failures**, 9 skips | observed (executable) |
| REQ cycles | **`has_cycles: false`** (CLI ↔ SCRIPTING and CLI ↔ VERSION fixed) | observed (structural) |
| CITDP policy | Canonical `tied/citdp/` documented; legacy `docs/citdp/` read-only (`docs/citdp/README.md`) | observed (supplemental) |
| Composition tests | **10** present; binding inventory gaps remain | residual risk |
| CLI docs alignment | Not audited end-to-end | recommended |

**E1 tranche summary:**

| Tranche | Tokens | Strict pass | Evidence |
|---|---|---|---|
| T1 | 5 CLI/help/parse | 5/5 | `E1-T1-tranche-evidence.md` |
| T2 | 11 search/query | 11/11 | `E1-T2-tranche-evidence.md` |
| T3 | 13 git scope | 13/13 | `E1-T3-tranche-evidence.md` |
| T4 | 19 output/sort/time/permission | 19/19 | `E1-T4-tranche-evidence.md` |
| T5 | 8 filters/excludes/metadata | 8/8 | `E1-T5-tranche-evidence.md` |

**E2 partial (2026-08-27):**

| Item | Result | Evidence |
|---|---|---|
| P0d CITDP policy | Policy + traceability docs + legacy README | `E2-P0d-P1a-evidence.md` |
| P1a REQ cycle | Directional `depends_on`; `related_to` for cross-links | `E2-P0d-P1a-evidence.md` |

**Remaining structural gaps:** sparse CLI binding inventory rows; documented CLI paths not fully cross-checked against tests; methodology snapshot not refreshed; E4 re-profile not run.

**Regression command (pinned):**

```bash
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
```

### 2.3 Next priorities (ordered)

| Priority | Work item | Status | Exit evidence |
|---|---|---|---|
| ~~P0a–P0c~~ | Sidecar migration + contracts (T1–T5) | **done** | 56/56 sidecars; 0 inline; strict pass all tranches |
| ~~P0d~~ | CITDP policy alignment | **done** | `tied/docs/citdp-policy.md`; `docs/citdp/README.md` |
| ~~P1a~~ | Break REQ dependency cycle | **done** | `tied_cycles` → `has_cycles: false` |
| ~~P1b~~ | CLI bindings inventory + composition tests | **done** | `binding_inventory_validate` ok; 15 rows |
| ~~P1c~~ | Documentation / code alignment | **done** | `cli-doc-test-evidence.md` flag↔test matrix |
| ~~P2~~ | Methodology snapshot refresh | **done** | `copy_files.sh --merge-vocab`; project YAML unchanged |
| ~~E4~~ | Evidence-chain re-profile | **done** | `integrated` profile at commit `37967d15` |

**Initiative closed.** Optional follow-ups: legacy `docs/citdp/` migration; methodology doc merge compare.

## 3. Phased roadmap

| Phase | Focus | Exit evidence | Status |
|---|---|---|---|
| E0 — Plan | refine-plan, tracker, CITDP open record, test strategy | `pre_implementation` gate allows tracker/CITDP | **done** |
| E1 — P0 structural | Sidecar migration; CITDP policy; contract precision | Sidecar paths resolve; strict `pseudocode_validate` per migrated tranche | **done** (T1–T5 closed) |
| E2 — P1 composition and traceability | REQ cycle break; CLI bindings; docs/code alignment | Composition tests fail on miswired triggers; documented CLI paths have executable evidence | **done** |
| E3 — P2 methodology refresh | Bootstrap snapshot refresh | Methodology files current; project-owned YAML unchanged | **done** |
| E4 — Re-profile | Fixed-commit evidence-chain profile | Compatible structural comparison after sidecar migration | **done** |

Open the tracker under `working/TIED-3.0-ALIGNMENT-SYNC/` before E1 work
begins (copy created at refine-plan).

## 4. Prioritized work

### P0 — Migrate inline pseudo-code (sidecar tranches)

Move inline `essence_pseudocode` bodies into project **pseudo-code sidecars**
and set `essence_pseudocode_path` on each IMPL detail row.

**Mechanics (every tranche):**

1. Create `tied/implementation-decisions/IMPL-{TOKEN}-pseudocode.md` (sibling
   of detail YAML; MCP `impl_detail_set_essence_pseudocode` writes this
   automatically and strips inline body from the YAML file).
2. Move body from inline `essence_pseudocode` to sidecar; confirm inline field
   absent from detail YAML after MCP write.
3. Optional explicit `essence_pseudocode_path` in detail YAML when tooling
   requires it; default resolution is sibling `IMPL-{TOKEN}-pseudocode.md`.
4. Add or repair **block lead comments** and **contract precision**
   (`PRE`/`POST`/`EFFECTS`; Layer B SHAPE-003..006 where applicable).
5. Run `pseudocode_validate` per token with `require_contracts: true` for
   migrated Active blocks **before closing the tranche**.
6. Run `lint_yaml` on changed YAML; `tied_validate_consistency` at tranche end;
   full Minitest when tokens have existing tests.

**Tranche status:**

| Tranche | Tokens | Sidecar | Contract strict pass | Status |
|---|---|---|---|---|
| T1 | 5 CLI/help/parse | done | **pass (5/5)** | **closed** |
| T2 | 11 search/query | done | **pass (11/11)** | **closed** |
| T3 | 13 git scope | done | **pass (13/13)** | **closed** |
| T4 | 19 output/sort/time/permission | done | **pass (19/19)** | **closed** |
| T5 | 8 filters/excludes/metadata | done | **pass (8/8)** | **closed** |

| Tranche | Priority tokens (start here) | Rationale |
|---|---|---|
| T1 | `IMPL-TREEGREP_CLI`, `IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH`, `IMPL-TREEGREP_BYTE_SIZE_PARSE`, `IMPL-TREEGREP_DECORATED_HELP_DISPLAY`, `IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH` | CLI seam; resolves cycle context; highest composition surface |
| T2 | Search root and query pipeline (`IMPL-TREEGREP_*SEARCH*`, `IMPL-TREEGREP_NAME_*`, `IMPL-TREEGREP_CONTENT_TEXT_MATCH`) | Core search behavior |
| T3 | Git scope family (`IMPL-TREEGREP_GIT_*`) | Isolated boundary; many similar tokens |
| T4 | Output, sort, time, permission (`IMPL-TREEGREP_*OUTPUT*`, `IMPL-TREEGREP_SORT_*`, `IMPL-TREEGREP_MODIFIED_*`, `IMPL-TREEGREP_PERMISSION_*`) | Formatting and filter seams |
| T5 | Remaining IMPL detail files | Close out stragglers |

**Acceptance:** all 56 IMPL rows use resolvable sidecar paths; strict
`pseudocode_validate` passes for every migrated Active block; no inline
`essence_pseudocode` bodies remain.

### P0 — Reconcile CITDP policy and storage (**closed** 2026-08-27)

Canonical path documented in `tied/docs/citdp-policy.md` and
`docs/tied-methodology-traceability.md`. Legacy archive read-only in
`docs/citdp/README.md`. Evidence: `E2-P0d-P1a-evidence.md`.

### P0 — Contract precision

Add `EFFECTS` and applicable Layer-B clauses to changed Active blocks during
sidecar migration (same tranche — do not defer).

**Acceptance:** no unresolved SHAPE-003..006 findings for migrated blocks
under strict `pseudocode_validate`.

### P1 — Break REQ dependency cycle (**closed** 2026-08-27)

Fixed mutual `depends_on` edges (CLI ↔ SCRIPTING_CONTRACT, CLI ↔ VERSION_METADATA)
by moving cross-links to `related_to` and keeping directional `depends_on` only
where semantically correct (e.g. CLI → VERSION_METADATA). `tied_cycles` reports
`has_cycles: false`. Evidence: `E2-P0d-P1a-evidence.md`.

### P1 — CLI bindings

Add binding inventory rows and UI-free composition tests for CLI entry-point
seams not already covered by the 10 existing composition tests.

**Acceptance:** missing or miswired trigger paths fail composition tests
before integration.

### P1 — Documentation/code alignment

Reconcile CLI documentation with actual behavior and test the documented paths.

**Acceptance:** documented commands and options have matching executable
evidence in the quality evidence matrix or tranche CITDP.

### P2 — Methodology snapshot refresh

Use the documented bootstrap refresh flow (`copy_files.sh` from the TIED source
repository) to reconcile the inherited methodology snapshot.

**Acceptance:** methodology files match the source snapshot without altering
project-owned YAML.

## 5. Test strategy outline

See `working/TIED-3.0-ALIGNMENT-SYNC/test-strategy.md` for the full outline.
Summary by phase:

| Phase | Test layers | Primary commands |
|---|---|---|
| E1 sidecar tranches | Pseudo-code validation; YAML lint; consistency | `pseudocode_validate`, `lint_yaml`, `tied_validate_consistency` |
| E1 contracts | Layer B shape checks on Active blocks | `pseudocode_validate` with `require_contracts: true` |
| E2 bindings | UI-free composition (extend existing 10) | Minitest composition tests under `test/treegrep/` |
| E2 cycle fix | Structural traceability | `tied_cycles`, `tied_validate_consistency` |
| E2 CLI docs | Executable path evidence | Minitest + documented CLI invocations |
| E4 re-profile | Evidence chain structural compare | `evidence_chain_profile_generate` at `integrated` depth |

**TDD rule:** sidecar and contract edits are specification-layer — validate
with `pseudocode_validate` before changing tests or code. If a tranche exposes
behavior drift, apply LEAP (IMPL first) and add RED tests before code.

**Regression:** run the full Minitest suite after each tranche that touches
tokens with existing unit or composition tests.

## 6. Session bootstrap (every remediation session)

1. Call `tied_config_get_base_path` and confirm it resolves to this repo's `tied/`.
2. PRELOAD glossaries from `tied/vocab/routing.md` before reading project YAML or source.
3. Keep `tied/methodology/` read-only except during the governed P2 refresh.
4. Update IMPL pseudo-code before tests or code when intent or flow changes.
5. Add failing Minitest/unit tests before production code; add UI-free composition tests before wiring.
6. Run project Ruby tests and `tied_validate_consistency` after changes.
7. Run `tied_verify` only if this project explicitly enables verification-gated mode.

## 7. Completion checklist (per tranche)

**T1 (2026-08-27):**

- [x] Sidecar migration for five CLI-seam tokens
- [x] `[REQ-TIED-3.0-ALIGNMENT-SYNC]` authored
- [x] `tied_validate_consistency` passes
- [x] Full Minitest passes (471 runs, 0 failures)
- [x] S11 test LEAP for sidecar layout
- [x] Contract precision — strict `pseudocode_validate` for all T1 tokens
- [x] Tranche evidence updated in `E1-T1-tranche-evidence.md` at close-out

**T2 (2026-08-27):**

- [x] Sidecar migration for eleven search/query tokens
- [x] `tied_validate_consistency` passes
- [x] Full Minitest passes
- [x] Contract precision — strict `pseudocode_validate` for all T2 tokens (11/11)
- [x] Tranche evidence close-out in `E1-T2-tranche-evidence.md`

**T3 (2026-08-27):**

- [x] Sidecar migration for thirteen git-scope tokens
- [x] `tied_validate_consistency` passes
- [x] Full Minitest passes
- [x] Contract precision — strict `pseudocode_validate` for all T3 tokens (13/13)
- [x] Tranche evidence close-out in `E1-T3-tranche-evidence.md`

**T4 (2026-08-27):**

- [x] Sidecar migration for nineteen output/sort/time/permission tokens
- [x] Contract precision — strict `pseudocode_validate` (19/19)
- [x] Tranche evidence close-out in `E1-T4-tranche-evidence.md`

**T5 (2026-08-27):**

- [x] Sidecar migration for eight filter/exclude/metadata tokens
- [x] Contract precision — strict `pseudocode_validate` (8/8)
- [x] Tranche evidence close-out in `E1-T5-tranche-evidence.md`

**E2 P0d + P1a (2026-08-27):**

- [x] CITDP policy docs aligned; legacy `docs/citdp/` documented
- [x] REQ cycle broken — `tied_cycles` passes
- [x] Evidence in `E2-P0d-P1a-evidence.md`

**Every tranche:**

- [ ] Vocabulary RESOLVE/RECORD/VALIDATE under `[PROC-VOCABULARY_INDEX]`
- [ ] IMPL pseudo-code updated and validated under `[PROC-PSEUDOCODE_VALIDATION]`
- [ ] Modules validated independently under `[REQ-MODULE_VALIDATION]`
- [ ] Binding inventory rows complete with composition or named E2E justification
- [ ] CITDP record or policy-backed skip for behavior-changing work
- [ ] `lint_yaml` on changed TIED YAML; Minitest for code changes
- [ ] `tied_validate_consistency` passes on the intended project tree
- [x] `tied_cycles` passes after P1 cycle tranche
- [ ] Residual risks recorded before closing the tranche

## 8. Residual risks

- **Sparse CLI binding rows** — P1b pending; composition tests exist but inventory may have gaps.
- **Documentation drift** — P1c pending; README/API paths not fully cross-checked against tests.
- **Legacy `docs/citdp/` schema** — documented read-only; field-mapping migration optional future tranche.
- **Methodology snapshot stale** — P2 refresh not yet run.
- Methodology-only traceability gaps are expected under
  `exclude_methodology_only_records: true` — do not treat as product defects.

## 9. Follow-up profile (E4)

Pin the commit after sidecar migration completes. Regenerate an evidence-chain
profile at **`integrated`** depth. Compare the same structural fields and
denominator fingerprint against the pilot baseline. Store artifacts under
`working/TIED-3.0-ALIGNMENT-SYNC/evidence-chain/`.
