# Traceable commit evidence — REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH

**Date:** 2025-12-11  
**REQ:** REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH  

## Tests

```bash
ruby -Ilib:test test/treegrep/directory_basename_text_match_test.rb
ruby -Ilib:test test/treegrep/search_root_directory_basename_match_test.rb
ruby -Ilib:test test/treegrep/cli_run_search_composition_test.rb
```

All passed at close-out.

## TIED

`tied_token_create_with_detail` for REQ/ARCH/IMPL pair; `tied_validate_consistency` (pre-existing project reference warnings unchanged).

## Feedback upstream

N/A — no `fb-*` receipt this session.