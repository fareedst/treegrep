# E2 P1b + P1c — execution evidence

**Request:** REQ-TIED-3.0-ALIGNMENT-SYNC  
**Date:** 2026-08-27  
**Phase:** E2 traceability — CLI bindings inventory + docs/code alignment — **closed**

## P1b — CLI bindings inventory + composition tests

**Deliverables:**

- `working/TIED-3.0-ALIGNMENT-SYNC/cli-binding-inventory.yaml` — 15 binding rows (CLI + pipeline seams)
- `working/TIED-3.0-ALIGNMENT-SYNC/cli-binding-inventory-validate.json` — validator payload
- `test/treegrep/cli_run_search_composition_test.rb` — new Phase G composition tests (4 tests)
- Updated `tied/docs/composition-coverage.md` — treegrep project inventory table

**Acceptance:**

- `binding_inventory_validate`: **ok: true** (15 rows, 0 diagnostics)
- New composition test covers CLI.run in-process search, version, match-logic kwargs, missing-query gate
- Composition test count: **13** `*_composition_test.rb` files + `s11_phase_h_test.rb` boundary file

## P1c — Documentation / code alignment

**Deliverables:**

- `working/TIED-3.0-ALIGNMENT-SYNC/cli-doc-test-evidence.md` — README/OptionParser flag ↔ Minitest matrix

**Acceptance:**

- Every flag in README `--help` snapshot mapped to executable test evidence (CLI, composition, or library with CLI kwargs path)
- `--match-logic` gap closed via new composition test

## Structural validation

- `tied_validate_consistency`: ok (2026-08-27, post-P1b)
- `tied_cycles`: has_cycles false (unchanged)

## Test regression

- Full Minitest: **475 runs, 2061 assertions, 0 failures**, 9 skips (2026-08-27)

## Commands

```bash
ruby -ryaml -rjson -e '...'  # build cli-binding-inventory-validate.json
.cursor/skills/tied-yaml/scripts/tied-cli.sh binding_inventory_validate @working/TIED-3.0-ALIGNMENT-SYNC/cli-binding-inventory-validate.json
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
.cursor/skills/tied-yaml/scripts/tied-cli.sh tied_validate_consistency '{}'
```

## Open (next)

- P2 — Methodology snapshot refresh
- E4 — Evidence-chain re-profile
