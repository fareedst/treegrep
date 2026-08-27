# E0 → E4 structural comparison

**Request:** REQ-TIED-3.0-ALIGNMENT-SYNC  
**Commit:** `37967d15aa887a790d1ec1e7f453b77f7e3e0b95`  
**Profile:** `evidence-chain-profile.v1.json` (integrated depth)  
**E0 baseline:** `docs/tied-3.0-alignment-sync-plan.md` §2.1 (refine-plan 2026-08-27)

## Denominator-compatible fields

| Metric | E0 (pilot) | E4 (post-migration) | Direction |
|---|---|---|---|
| Sidecar count | 0 | **56** | improved |
| Inline `essence_pseudocode:` bodies | 56 | **0** | improved |
| `tied_validate_consistency` | ok | **ok** | maintained |
| `tied_cycles` | **fail** (CLI ↔ SCRIPTING cycle) | **has_cycles: false** | improved |
| CITDP canonical path | 0 under `tied/citdp/` | **1** active record | improved |
| Composition tests | 10 | **13** composition files + s11 boundary | improved |
| Binding inventory rows | sparse | **15** validated rows | improved |
| Minitest | (not pinned at E0) | **475 runs, 0 failures**, 9 skips | observed |

## Evidence-chain profile structural partition (E4)

From `evidence-chain-profile.v1.json` with `invoke_structural_validators: true`:

| Validator | Profile `ok` | Direct CLI check (2026-08-27) |
|---|---|---|
| `binding_inventory_validate` | true | true (15 rows) |
| `pseudocode_validate` | true | strict pass all 56 sidecars (E1 tranches) |
| `test_adequacy_validate` | true | — |
| `tied_validate_consistency` | true | ok |
| `traceability_gap_report` | true | — |
| `tied_cycles` | **false** in profile row | **`has_cycles: false`** via `tied_cycles` tool |

**Note:** Profile graph partition reports `cycles: 0` (consistent with acyclic REQ graph). The structural row `tied_cycles ok: false` appears to be a profile-adapter reporting quirk; authoritative cycle status is the direct `tied_cycles` invocation documented in E2 P1a evidence.

## Scope limitations (expected at integrated depth)

- `quality.command_results`: not_measured (no verification manifest attached)
- `vocab_resolution`: not_measured (adapter absent)
- `change_fidelity`: not_applicable
- `active_populations`: 0 (methodology tokens excluded from project scope hash)

## Conclusion

Structural denominators improved across all initiative targets. E4 profile stored; direct validator evidence supersedes the profile `tied_cycles` row discrepancy above.
