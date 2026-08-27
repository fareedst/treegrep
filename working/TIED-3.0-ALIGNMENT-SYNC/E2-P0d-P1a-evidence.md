# E2 P0d + P1a — execution evidence

**Request:** REQ-TIED-3.0-ALIGNMENT-SYNC  
**Date:** 2026-08-27  
**Phase:** E2 traceability — CITDP policy alignment + REQ cycle break — **closed**

## P0d — CITDP policy alignment

**Changes:**

- Added **Storage locations** table to `tied/docs/citdp-policy.md` (canonical `tied/citdp/` vs legacy `docs/citdp/`)
- Updated `docs/tied-methodology-traceability.md` — canonical/legacy split in CITDP section, quantified table, mechanism row, one-REQ touch table
- Added `docs/citdp/README.md` — legacy archive read-only notice with migration notes

**Acceptance:**

- Policy docs agree on canonical path `tied/citdp/`
- Legacy `docs/citdp/` documented as read-only archive (33 records)
- No conflicting lifecycle guidance between policy and traceability doc

## P1a — REQ cycle break

**Cycles found (before):**

1. `REQ-TREEGREP_CLI` ↔ `REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH`
2. `REQ-TREEGREP_CLI` ↔ `REQ-TREEGREP_VERSION_METADATA`

**Fix (directional dependency):**

| REQ | Change |
|---|---|
| `REQ-TREEGREP_CLI` | Removed `depends_on` → `SCRIPTING_CONTRACT`; moved to `related_to`. Kept `depends_on` → `VERSION_METADATA` (CLI consumes Version). |
| `REQ-TREEGREP_VERSION_METADATA` | Removed `depends_on` → `CLI`; added `related_to` → CLI, SCRIPTING_CONTRACT, CONCISE_USAGE_HELP |

**Rationale:** Scripting contract and version metadata are **consumed by** the CLI; library Version module does not depend on CLI existing first.

## Structural validation

- `tied_cycles`: **has_cycles: false** (2026-08-27)
- `tied_validate_consistency`: ok true (2026-08-27)

## Test regression

- Full Minitest: **471 runs, 2048 assertions, 0 failures**, 9 skips (2026-08-27)

## Commands

```bash
.cursor/skills/tied-yaml/scripts/tied-cli.sh tied_cycles '{}'
tied_validate_consistency
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
```

## Open (next)

- P1b — CLI bindings inventory + composition tests
- P1c — Documentation / code alignment
