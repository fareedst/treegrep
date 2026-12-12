# IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH essence pseudocode

## VALIDATE_DIRECTORY_ONLY_SEARCH_RUN_QUERIES

```text
# [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
# How: Dir-only runs require active directory query and inactive name/content queries; CLI mirrors with usage errors for incompatible flags.
VALIDATE_DIRECTORY_ONLY_SEARCH_RUN_QUERIES!(directory_query, filename_query, content_query):
  IF NOT directory_query_active?(directory_query) THEN RAISE ArgumentError
  IF name_query_active?(filename_query) OR content_query_active?(content_query) THEN
    RAISE InvalidDirectoryOnlyQueryCompositionError
```

## CLI_DIRECTORY_MODE_ROUTE

```text
# [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CLI] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
CLI.run:
  IF directory_query_active?(opts[:dir]):
    IF directory_mode_usage_conflict_message(...) THEN usage exit
    run_directory_search(...)
  ELSE
    run_search(...)  # existing -n / -e path
```