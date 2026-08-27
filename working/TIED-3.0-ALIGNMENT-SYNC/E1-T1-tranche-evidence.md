# E1 T1 tranche — execution evidence

**Request:** REQ-TIED-3.0-ALIGNMENT-SYNC  
**Date:** 2026-08-27  
**Phase:** E1 P0 sidecar migration T1 — **closed**

## Completed

| Token | Sidecar | Inline cleared | Strict `pseudocode_validate` |
|---|---|---|---|
| IMPL-TREEGREP_BYTE_SIZE_PARSE | yes | yes | pass |
| IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH | yes | yes | pass |
| IMPL-TREEGREP_DECORATED_HELP_DISPLAY | yes | yes | pass |
| IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH | yes | yes | pass |
| IMPL-TREEGREP_CLI | yes | yes | pass |

## REQ authored

- `REQ-TIED-3.0-ALIGNMENT-SYNC` via `tied_token_create_with_detail`

## Structural validation

- `tied_validate_consistency`: ok true (2026-08-27, post contract close-out)
- `pseudocode_validate` with `require_contracts: true`: **5/5 pass** (2026-08-27 build-plan)

## Test regression

- Full Minitest: **471 runs, 2048 assertions, 0 failures**, 9 skips (2026-08-27)
- LEAP: `test/treegrep/s11_phase_h_test.rb` reads `-pseudocode.md` sidecar when present

## Contract close-out (P0a)

- Added `Contract:` blocks with PRE/POST/EFFECTS (and DATA_TRANSITION / FAILURE_MODES where required) to all Active blocks
- Moved block-lead `# [IMPL-*]` comments inside block bodies where validator requires token linkage

## Commands

```bash
tied_validate_consistency
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
# per token:
pseudocode_validate token=IMPL-TREEGREP_CLI require_contracts=true
```
