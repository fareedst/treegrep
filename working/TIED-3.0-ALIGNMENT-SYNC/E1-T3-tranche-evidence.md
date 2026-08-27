# E1 T3 tranche — execution evidence

**Request:** REQ-TIED-3.0-ALIGNMENT-SYNC  
**Date:** 2026-08-27  
**Phase:** E1 P0 sidecar migration T3 (git scope family) — **closed**

## Sidecar migration (complete)

Migrated **13** git-scope tokens via `impl_detail_set_essence_pseudocode`:

- IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH
- IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
- IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
- IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
- IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
- IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
- IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
- IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
- IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
- IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH
- IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH
- IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
- IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH

**Progress after T3 close-out:** 29/56 sidecars; **27** inline bodies remain (T4 + T5).

## Contract close-out (P0a)

- Injected per-Active-block `Contract:` blocks (PRE/POST/EFFECTS/FAILURE_MODES/DATA_TRANSITION) on all T3 sidecars
- Added inner block-lead `# [IMPL-*]` comments where trailing cross-IMPL references were absorbed by prior FUNCTION blocks
- Added `END FUNCTION` / `END PROCEDURE` terminators on stub/reference blocks
- Replaced `CALL` in comment lines with `invoke` where comment-scoped parsing applied (hub)

## Structural validation

- `tied_validate_consistency`: ok true (2026-08-27)
- `pseudocode_validate` with `require_contracts: true`: **13/13 pass**

## Test regression

- Full Minitest: **471 runs, 2048 assertions, 0 failures**, 9 skips (2026-08-27)

## Commands

```bash
tied_validate_consistency
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
```

## Open (next tranche)

- T4 sidecar migration + contract close-out (19 tokens)
- T5 sidecar migration + contract close-out (8 tokens)
