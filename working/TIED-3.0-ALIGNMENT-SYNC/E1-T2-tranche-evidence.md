# E1 T2 tranche — execution evidence

**Request:** REQ-TIED-3.0-ALIGNMENT-SYNC  
**Date:** 2026-08-27  
**Phase:** E1 P0 sidecar migration T2 — **closed**

## Sidecar migration (complete)

| Token | Sidecar | Inline cleared | Strict `pseudocode_validate` |
|---|---|---|---|
| IMPL-TREEGREP_DEFAULT_SEARCH_ROOT | yes | yes | pass |
| IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT | yes | yes | pass |
| IMPL-TREEGREP_MISSING_SEARCH_ROOT | yes | yes | pass |
| IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY | yes | yes | pass |
| IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH | yes | yes | pass |
| IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH | yes | yes | pass |
| IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH | yes | yes | pass |
| IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH | yes | yes | pass |
| IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH | yes | yes | pass |
| IMPL-TREEGREP_CONTENT_TEXT_MATCH | yes | yes | pass |
| IMPL-TREEGREP_FILENAME_TEXT_MATCH | yes | yes | pass |

**Progress after T2 close-out:** 16/56 sidecars; all T2 tokens pass strict contract validation.

## Contract close-out (P0a)

- Injected `Contract:` blocks (PRE/POST/EFFECTS/FAILURE_MODES/DATA_TRANSITION) on Active blocks
- Added cross-IMPL `DATA:` primitive references; replaced `CALL` in comments with `invoke` where validator parsed comment text
- Demoted duplicate `CONTRACT FILE_NAME_TEXT_KEEP` header that merged block scope with `COMPOSITION`

## Structural validation

- `tied_validate_consistency`: ok true (2026-08-27)
- `pseudocode_validate` with `require_contracts: true`: **11/11 pass**

## Test regression

- Full Minitest: **471 runs, 2048 assertions, 0 failures**, 9 skips (2026-08-27)

## Commands

```bash
tied_validate_consistency
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
```
