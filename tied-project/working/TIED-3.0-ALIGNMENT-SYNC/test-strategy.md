# Test strategy — TIED 3.0 alignment sync

**Request token:** `REQ-TIED-3.0-ALIGNMENT-SYNC`  
**Plan:** `docs/tied-3.0-alignment-sync-plan.md`  
**depth_tier:** `minimal` (initiative); `integrated` for E4 profile only  
**Assurance profile:** `baseline-functional`

## 1. Change definition (test lens)

| Dimension | Current (2026-08-27) | Desired |
|---|---|---|
| IMPL pseudo-code | **29 sidecars**, **27** inline bodies (T4 19 + T5 8) | All bodies in sidecars with `essence_pseudocode_path` |
| Contract shape | Partial EFFECTS / Layer B coverage | SHAPE-003..006 satisfied on migrated Active blocks |
| CITDP storage | 33 legacy records in `docs/citdp/` | New records in `tied/citdp/`; legacy documented |
| REQ graph | Cycle CLI ↔ SCRIPTING_CONTRACT | Acyclic per `tied_cycles` |
| Bindings | 10 composition tests; sparse inventory | Inventory complete; gaps fail composition tests |

**Non-goals:** new product features; methodology YAML edits except P2 refresh;
runtime behavior changes unless LEAP exposes existing drift.

## 2. Test layers by work item

### P0 — Sidecar migration (T1–T5)

| Layer | What to verify | Tool / artifact |
|---|---|---|
| Structural | Sidecar path resolves; block leads present | `pseudocode_validate` per IMPL token |
| Contract | PRE/POST/EFFECTS on Active blocks | `pseudocode_validate` `require_contracts: true` |
| Index integrity | IMPL rows point at sidecars | `tied_validate_consistency` |
| YAML validity | Changed detail/index files | `lint_yaml` |

**No new unit tests** unless LEAP discovers behavior not covered by existing
Minitest files. Sidecar work is spec-layer.

### P0 — CITDP policy alignment

| Layer | What to verify | Tool / artifact |
|---|---|---|
| Policy docs | Single canonical path narrative | Manual diff `tied/docs/citdp-policy.md` vs project docs |
| New record shape | Open CITDP validates | `citdp_record_write` / `lint_yaml` on `tied/citdp/CITDP-TIED-3.0-ALIGNMENT-SYNC.yaml` |
| Legacy migration | Each migrated legacy file validates | `lint_yaml` per `docs/citdp/` file moved or copied |

### P1 — REQ cycle break

| Layer | What to verify | Tool / artifact |
|---|---|---|
| Graph | No REQ cycles | `tied_cycles` → `has_cycles: false` |
| Consistency | Indexes still valid | `tied_validate_consistency` |

### P1 — CLI bindings and docs

| Layer | What to verify | Tool / artifact |
|---|---|---|
| Composition | Trigger→callee wiring | New/extended `*_composition_test.rb` under `test/treegrep/` |
| Binding inventory | Rows match tests | `binding_inventory_validate` |
| Executable docs | Documented flags/paths run | Minitest or scripted CLI invocations with exit code capture |

### P2 — Methodology refresh

| Layer | What to verify | Tool / artifact |
|---|---|---|
| Snapshot diff | Methodology updated; project YAML untouched | `copy_files.sh` + `tied_validate_consistency` |
| Vocab routing | Client handoff still valid | Read `tied/vocab/routing.md` post-refresh |

### E4 — Evidence-chain re-profile

| Layer | What to verify | Tool / artifact |
|---|---|---|
| Structural compare | Same denominators; improved sidecar metrics | `evidence_chain_profile_generate` depth `integrated` |
| Provenance | Manifest + validator wiring | `quality_evidence_collect_manifest` then profile generate |

## 3. Regression commands (executable evidence — pin at E1)

Record exact commands and exit codes in the tranche CITDP or tracker when first run:

```bash
# Structural (MCP or tied-cli equivalent)
tied_validate_consistency
tied_cycles
tied_scoped_analysis_run mode=traceability_gap_report

# Ruby regression (adjust to project harness)
ruby -Ilib:test -e 'Dir["test/**/*_test.rb"].each { |f| load f }'

# Per-tranche pseudo-code
pseudocode_validate token=IMPL-TREEGREP_CLI require_contracts=true
```

## 4. RED / GREEN policy

- **Specification changes (sidecars, contracts):** validate pseudo-code first;
  only add RED tests if three-way alignment reveals missing test coverage.
- **Binding/wiring changes:** RED composition test before wiring code.
- **Doc-only changes:** no tests unless docs claim behavior — then executable
  evidence required.

## 5. Quality evidence matrix (initiative minimum)

| Attribute | Applicability | Evidence method |
|---|---|---|
| baseline-functional | applicable | `tied_validate_consistency`, `pseudocode_validate`, Minitest suite |
| external-input/security | not_applicable | No new attack surface in spec migration |
| data-integrity/migration | applicable (CITDP tranche) | `lint_yaml` on migrated CITDP files |
| stateful-reliability | not_applicable | — |
| performance/scale | not_applicable | — |

## 6. Residual test gaps

- T3 strict `pseudocode_validate` not yet run (13 tokens); pilot hub sample
  shows `MISSING_CONTRACT` and `MISSING_BLOCK_TOKEN_LINK` — close in P0a before T4.
- `binding_inventory_validate` and batch `pseudocode_validate`: run per tranche
  with sidecar path payloads (see pending plan batch script).
- Full Minitest pinned at E1: **471 runs, 0 failures**, 9 skips (2026-08-27).
