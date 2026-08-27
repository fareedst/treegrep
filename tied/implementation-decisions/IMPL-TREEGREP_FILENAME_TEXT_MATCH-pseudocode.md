# [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
# Summary: Keep a file path when the file-name query is empty (no filter); if regex mode, BASENAME matches compiled Regexp (caller regexp: or REGEXP_COMPILE from q), invalid pattern fails run per invalid-regex REQ; elif literal modes, substring per smart_case/case_sensitive; traversed paths are emitted unchanged.

# [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
# S11 E2E boundary: none in repository (no bin/, no UI); not e2e_only — coverage is unit and composition only.

DATA:
  PATH_MATCHES_SEARCH_RUN — defined in IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH


DATA:
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Map to Ruby String, File.basename, String#include?, String#downcase; no I/O in this module.
  Primitives (stdlib-aligned):
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: Table of stdlib-aligned helpers; same REQ/ARCH/IMPL as DATA header above.
    STRING(x) -> string
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: Last path segment only; directory segments out of scope per REQ.
    BASENAME(path: path_string) -> string
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: Ruby String#downcase semantics; locale tailoring out of scope for insensitive branch.
    DOWNCASE(s: string) -> string
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: True when needle is a contiguous substring of haystack (Ruby String#include?).
    SUBSTRING_MATCH_LITERAL(haystack: string, needle: string) -> boolean
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
    # How: True when q matches Ruby Regexp /[[:upper:]]/ (POSIX upper class in q encoding).
    QUERY_HAS_UPPER(q: string) -> boolean
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
    # How: Aligns with Ruby FilenameTextMatch.filename_regexp!: empty or whitespace-only pattern after strip → raise ArgumentError (caller must not treat as regex compile; use keep_path? no-op when no filter). Regexp.new(pattern_string); on RegexpError → raise InvalidFilenameRegexError with invalid file-name regex wording ([REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]) — not ArgumentError. FILE_NAME_TEXT_KEEP regex branch uses precompiled regexp or this compile path.
    REGEXP_COMPILE(pattern: string) -> regexp
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
    # How: Ruby Regexp#match? against full basename string; anchors in pattern control whole-name match.
    REGEXP_MATCHES_BASENAME(re: regexp, base: string) -> boolean

# DOCUMENT CONTRACT FILE_NAME_TEXT_KEEP:
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  # How: Pure predicate; no filesystem access beyond what callers pass as path string.
  INPUT: path: path_string; filename_query: value coercible to string; case_sensitive: boolean; smart_case: boolean; regex: boolean; regexp: optional precompiled regexp when regex true
  OUTPUT: boolean
  CONTROL: Empty or whitespace-only query after strip → true (no filter) [REQ-TREEGREP_FILENAME_TEXT_MATCH].

FUNCTION FILE_NAME_TEXT_KEEP(path, filename_query, case_sensitive: boolean, smart_case: boolean, regex: boolean, regexp: optional regexp) -> boolean:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ boundary — empty or whitespace-only file-name query does not filter results.
  LET q := STRING(filename_query)
  IF q.strip IS EMPTY THEN
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: Empty or whitespace-only file-name query is a no-op filter (aligns NAME_QUERY_ACTIVE / FILE_NAME_TEXT_KEEP boundary with [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
    RETURN true
  END IF
  LET base := BASENAME(path)
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  # How: regex true ignores case_sensitive and smart_case; re := regexp if present else REGEXP_COMPILE(q) — invalid pattern aborts run (typed error), not a per-path false; zero matches when re valid → false per path.
  IF regex IS true THEN
    LET re := (regexp IF present ELSE REGEXP_COMPILE(q))
    RETURN REGEXP_MATCHES_BASENAME(re, base)
  END IF
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: smart_case true ignores case_sensitive; QUERY_HAS_UPPER(q) true → sensitive literal match; else insensitive downcase branch.
  IF smart_case IS true THEN
    IF QUERY_HAS_UPPER(q) IS true THEN
      # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
      # How: Uppercase in q forces case-sensitive literal SUBSTRING_MATCH_LITERAL(base, q).
      RETURN SUBSTRING_MATCH_LITERAL(base, q)
    END IF
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
    # How: No uppercase in q — insensitive literal branch same as non-smart insensitive mode.
    RETURN SUBSTRING_MATCH_LITERAL(DOWNCASE(base), DOWNCASE(q))
  END IF
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # How: Exact letter case and literal non-letters via SUBSTRING_MATCH_LITERAL on base and q.
  IF case_sensitive IS true THEN
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
    # How: Sensitive literal substring on basename and q.
    RETURN SUBSTRING_MATCH_LITERAL(base, q)
  END IF
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]
  # How: Ignore letter case via DOWNCASE(base).includes?(DOWNCASE(q)); ranking closer matches out of scope; paths not rewritten.
  RETURN SUBSTRING_MATCH_LITERAL(DOWNCASE(base), DOWNCASE(q))
END FUNCTION

CONTRACT FULL_SEARCH_WITH_FILENAME_FILTER:
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Aligns ORDER with IMPL-TREEGREP_DEFAULT_SEARCH_ROOT / IMPL-TREEGREP_MISSING_SEARCH_ROOT pipeline (attach before traverse on success).
  INPUT: user_root_path: optional string; process_cwd: absolute_directory_path; run_summary: map; filename_query; case_sensitive: boolean; smart_case: boolean; regex: boolean; regexp: optional regexp
  OUTPUT: on success, run_summary.effective_search_root set and matcher collects paths of kept files; on EFFECTIVE_SEARCH_ROOT error, no summary mutation and no traversal [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT]
  CONTROL: Filename filter does not widen subtree beyond TRAVERSE_FOR_SEARCH [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT].

# [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
# How: Full run — resolve root, record summary, traverse, filter by basename; invalid file-name regex fails before match collection when compile runs at traverse start; on-disk path spelling preserved in emitted paths.
COMPOSITION (composed_with IMPL-TREEGREP_DEFAULT_SEARCH_ROOT, IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT via SearchRoot.traverse_for_search):
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: ATTACH_SUMMARY_SEARCH_ROOT is defined in IMPL-TREEGREP_DEFAULT_SEARCH_ROOT; VALIDATE_SEARCH_RUN_QUERIES ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]) runs after ATTACH and before TRAVERSE_FOR_SEARCH on conforming runs; TRAVERSE_FOR_SEARCH is owned by IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT. Filename matcher does not replace those IMPLs — callback composition only. EFFECTIVE_SEARCH_ROOT delegates explicit user_root_path to RESOLVE_EXPLICIT_SEARCH_ROOT, which applies [IMPL-TREEGREP_MISSING_SEARCH_ROOT] and [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] in the same resolver code path ([IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]) — this IMPL depends on that ordering but does not redefine those errors. Cross-IMPL — combined filename + content pipelines call FILE_NAME_TEXT_KEEP (this IMPL) before CALL MATCHES_IN_FILE from [IMPL-TREEGREP_CONTENT_TEXT_MATCH] on the same file_path ([ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]); conforming dual-query runs may instead invoke PATH_MATCHES_SEARCH_RUN ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]) inside the callback, which delegates to FILE_NAME_TEXT_KEEP and MATCHES_IN_FILE.
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: ORDER — EFFECTIVE_SEARCH_ROOT → ATTACH → VALIDATE ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]) → TRAVERSE; callback may invoke FILE_NAME_TEXT_KEEP alone (name-only / simple pipeline) or PATH_MATCHES_SEARCH_RUN (SearchMatch) which CALLs this IMPL’s FILE_NAME_TEXT_KEEP when name filter applies.
  ORDER: EFFECTIVE_SEARCH_ROOT → (on success) ATTACH_SUMMARY_SEARCH_ROOT → VALIDATE_SEARCH_RUN_QUERIES (IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH) → TRAVERSE_FOR_SEARCH with match_callback that applies FILE_NAME_TEXT_KEEP → emit path if true
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: SHARED_DATA — effective_root and summary from default IMPL; traversed paths from explicit TRAVERSE; keep predicate stateless in filename module.
  SHARED_DATA: effective_root from EFFECTIVE_SEARCH_ROOT; run_summary.effective_search_root from ATTACH_SUMMARY_SEARCH_ROOT; file paths from TRAVERSE_FOR_SEARCH (same module lib/treegrep/search_root.rb for root pipeline; lib/treegrep/filename_text_match.rb for keep predicate).
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: PRE — callback receives regular file paths under effective_root from TRAVERSE_FOR_SEARCH ([IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]).
  PRE: path is a regular file from traversal under effective root
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: POST — emitted paths ⊆ traversed files; strip-empty query keeps all basenames; spelling unchanged from walker.
  POST: emitted paths are a subset of traversed files (or all files when query is no-op); basename spelling matches filesystem / walker output
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  # How: ON failure — root/validate pipeline collision (no traverse); EmptySearchQueriesError before traverse; invalid file-name regex typed error from this IMPL’s REGEXP_COMPILE path.
  ON failure: EFFECTIVE_SEARCH_ROOT error — no ATTACH, no VALIDATE, no TRAVERSE, no filename emissions (pipeline collision per IMPL-TREEGREP_DEFAULT_SEARCH_ROOT; missing path [IMPL-TREEGREP_MISSING_SEARCH_ROOT], non-directory [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY], default cwd ENOENT → InvalidSearchRootError, non-ENOENT errno from default-branch realpath propagate unchanged per IMPL-TREEGREP_DEFAULT_SEARCH_ROOT). EmptySearchQueriesError from IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH — no TRAVERSE when both queries inactive after strip. Invalid file-name regex ([REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]) — no emitted matches; raise before successful collection when compile occurs at traverse entry. Empty regex pattern at filename_regexp! — ArgumentError per REGEXP_COMPILE contract above.
