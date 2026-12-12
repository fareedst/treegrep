# IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH essence pseudocode

## DIRECTORY_BASENAME_TEXT_KEEP

```text
# [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
# How: CI literal substring on File.basename for directory paths only; delegate to FilenameTextMatch.
INPUT: path, directory_query
PRE: path is a directory when query is non-empty after strip
POST: boolean keep for basename match
DIRECTORY_BASENAME_TEXT_KEEP(path, directory_query):
  IF NOT File.directory?(path) THEN RETURN false
  RETURN FilenameTextMatch.keep_path?(path, directory_query, case_sensitive: false, regex: false)
```

## TRAVERSE_YIELD_MATCHING_DIRECTORIES

```text
# [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
# How: After exclude/hidden prune predicates, yield directory paths that pass DIRECTORY_BASENAME_TEXT_KEEP; skip file branch when directory_basename_query active.
TRAVERSE_FOR_SEARCH(..., directory_basename_query, &callback):
  FOR path IN search_find_each(root):
    IF File.directory?(path):
      IF NOT directory_traversal_pruned?(path): 
        IF DIRECTORY_BASENAME_TEXT_KEEP(path, directory_basename_query):
          callback.call(path)
    ELSIF File.file?(path):
      IF directory_basename_query active THEN NEXT
      ... existing file gates ...
```

## EACH_MATCHING_DIRECTORY_PATH

```text
# [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
EACH_MATCHING_DIRECTORY_PATH_AFTER_VALIDATING_QUERIES(root, directory_query, max_results, **traverse_kw):
  VALIDATE_DIRECTORY_ONLY_SEARCH_RUN_QUERIES!(directory_query, "", "")
  VALIDATE_MAX_RESULTS!(max_results)
  count = 0
  TRAVERSE_FOR_SEARCH(root, directory_basename_query: directory_query, **traverse_kw) { |path|
    YIELD path
    count += 1
    BREAK IF max_results reached
  }
```