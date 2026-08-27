# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
# Summary: Gate on CONTENT_FILTER_ACTIVE. Public scan entrypoints return a hit list (possibly empty), nil when invert_match and the scan is suppressed by byte-cap or default binary skip (suppressed scans must not be inverted into eligibility), or :unreadable when permission_behavior is soft and EACCES/EPERM occurs during line reads. Non-file path → empty list; Errno::ENOENT → empty list. Regex: compile before byte-cap; whole_word ignored. Literal: substring or word-boundary escaped literal regexp with same effective case policy as substring ([ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]). MATCHES_IN_BLOB mirrors file rules on in-memory bytes ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]).

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# S11 E2E boundary: none in repository (no bin/, no UI); not e2e_only — coverage is unit and composition only.

DATA:
  PATH_MATCHES_SEARCH_RUN — defined in IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH


# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# How: Predicate — true when STRING(content_query).strip is non-empty; shared definition with CONTENT_QUERY_ACTIVE in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH.
FUNCTION CONTENT_FILTER_ACTIVE(content_query) -> boolean:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  RETURN NOT (STRING(content_query).strip IS EMPTY)
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
# How: Compile pattern_string to Regexp; empty/strip-empty → ArgumentError; RegexpError → InvalidContentRegexError with invalid content regex wording; maps to Ruby content_regexp!.
FUNCTION CONTENT_REGEXP!(pattern_string) -> regexp:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF STRING(pattern_string).strip IS EMPTY THEN RAISE ArgumentError END IF
  TRY compile Regexp from pattern_string
  CATCH pattern error THEN RAISE InvalidContentRegexError END CATCH
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
# How: Byte length of file at path for gates and sniff; same path string as foreach; syscall errors propagate; maps to Ruby File.size.
DATA FILE_BYTE_SIZE(path: path_string) -> integer

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
# How: Prefix length bound for binary sniff — maps to Ruby BINARY_SNIFF_PREFIX_BYTES.
CONSTANT BINARY_SNIFF_PREFIX_BYTES := 8192

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
# How: Primitive for prefix read — maps to Ruby File.binread(path, len); same path string as FILE_BYTE_SIZE; syscall errors propagate.
DATA READ_BINARY_PREFIX(path: path_string, length: integer) -> bytes

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
# How: Empty file → not binary; read min(size, BINARY_SNIFF_PREFIX_BYTES) bytes; NUL → binary; else interpret sample as UTF-8 — invalid encoding → binary; syscall errors propagate; maps to Ruby content_file_sniff_binary?.
FUNCTION CONTENT_FILE_SNIFF_BINARY(path) -> boolean:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  LET sz := FILE_BYTE_SIZE(path)
  IF sz IS 0 THEN RETURN false END IF
  LET sample := READ_BINARY_PREFIX(path, min(sz, BINARY_SNIFF_PREFIX_BYTES))
  IF sample CONTAINS NUL THEN RETURN true END IF
  IF sample IS NOT valid UTF-8 THEN RETURN true END IF
  RETURN false
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
# How: True only when max_content_file_bytes is positive Integer and FILE_BYTE_SIZE(path) >= max; maps to Ruby skip_content_line_reads_for_byte_cap?.
FUNCTION SKIP_CONTENT_LINE_READS_FOR_BYTE_CAP(path, max_content_file_bytes) -> boolean:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF max_content_file_bytes IS NOT positive Integer THEN RETURN false END IF
  LET sz := FILE_BYTE_SIZE(path)
  RETURN sz >= max_content_file_bytes
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
# How: Byte length of in-memory blob for gates and sniff (maps to Ruby bytesize / slice).
DATA BLOB_BYTE_SIZE(blob: blob_string) -> integer

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
# How: Prefix sniff on bytes — same NUL / invalid UTF-8 policy as CONTENT_FILE_SNIFF_BINARY ([REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]).
FUNCTION CONTENT_BLOB_SNIFF_BINARY(blob) -> boolean
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
# How: True when max_content_file_bytes is positive Integer and BLOB_BYTE_SIZE(blob) >= max.
FUNCTION SKIP_CONTENT_SCAN_FOR_BYTE_CAP_ON_SIZE(byte_size, max_content_file_bytes) -> boolean:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF max_content_file_bytes IS NOT positive Integer THEN RETURN false END IF
  RETURN byte_size >= max_content_file_bytes
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# How: maps to File.file? before body scan.
DATA regular_file_exists(path_str: path_string) -> boolean

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
# How: Line matches escaped literal q at word boundaries; case-insensitive when effective_sensitive is false ([ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]).
FUNCTION WORD_BOUNDARY_LITERAL_REGEXP_MATCH(line, q, effective_sensitive: boolean) -> boolean
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
# How: UTF-8 line iterator with newline stripped — maps to utf8_each_line_chomp in Ruby (invalid bytes replaced before split); used by MATCHES_IN_STRING_BODY / MATCHES_IN_BLOB.
DATA UTF8_EACH_LINE_CHOMP(blob_str: blob_string) -> iterable of (1-based line index, line text)

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
# How: Core file-body scan after active-query and regular-file preconditions in MATCHES_IN_FILE. Output list or nil when invert_match and scan suppressed (byte cap or binary sniff) — [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]. Regex: whole_word ignored. Literal: whole_word uses WORD_BOUNDARY_LITERAL_REGEXP_MATCH per [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH].
FUNCTION MATCHES_IN_FILE_BODY(path_str, q, case_sensitive: boolean, smart_case: boolean, max_content_file_bytes: optional integer, regex: boolean, regexp: optional regexp, include_binary: boolean, whole_word: boolean, invert_match: boolean) -> list of maps OR nil:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF regex IS true THEN
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
    LET re := (regexp IF present ELSE CONTENT_REGEXP!(q))
    IF SKIP_CONTENT_LINE_READS_FOR_BYTE_CAP(path_str, max_content_file_bytes) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
    IF NOT include_binary AND CONTENT_FILE_SNIFF_BINARY(path_str) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
    LET out := empty list
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
    # How: Accumulate one hit row per line where compiled regex matches ([REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]).
    FOR each line L with 1-based index N from UTF-8 text file at path_str (newline stripped) DO
      IF re MATCHES_LINE L THEN append { line_number: N, line: L } to out END IF
    END FOR
    RETURN out
  END IF
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # How: Literal path — byte-cap then default binary sniff before line loop; invert_match on suppressed scan returns nil ([REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]).
  IF SKIP_CONTENT_LINE_READS_FOR_BYTE_CAP(path_str, max_content_file_bytes) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
  IF NOT include_binary AND CONTENT_FILE_SNIFF_BINARY(path_str) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
  LET out := empty list
  FOR each line L with 1-based index N from UTF-8 text file at path_str (newline stripped) DO
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
    IF smart_case IS true THEN LET effective_sensitive := REGEXP_MATCH(q, POSIX_UPPERCLASS) ELSE LET effective_sensitive := case_sensitive END IF
    IF whole_word IS true THEN
      LET hit := WORD_BOUNDARY_LITERAL_REGEXP_MATCH(L, q, effective_sensitive)
    ELSE
      IF effective_sensitive IS true THEN
        LET hit := SUBSTRING_MATCH_LITERAL(L, q)
      ELSE
        LET hit := SUBSTRING_MATCH_LITERAL(DOWNCASE(L), DOWNCASE(q))
      END IF
    END IF
    IF hit THEN append { line_number: N, line: L } to out END IF
  END FOR
  RETURN out
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] (same case/regex/binary/invert/whole_word as MATCHES_IN_FILE_BODY)
# How: In-memory UTF-8 line iteration (invalid bytes replaced before split) — maps to utf8_each_line_chomp then same per-line rules as file body.
FUNCTION MATCHES_IN_STRING_BODY(blob_str, q, case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match) -> list of maps OR nil:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  LET sz := BLOB_BYTE_SIZE(blob_str)
  IF regex IS true THEN
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
    # How: Regex branch on blob — mirror MATCHES_IN_FILE_BODY regex branch ordering (compile re, byte-cap gate, blob binary sniff, then line accumulation).
    LET re := (regexp IF present ELSE CONTENT_REGEXP!(q))
    IF SKIP_CONTENT_SCAN_FOR_BYTE_CAP_ON_SIZE(sz, max_content_file_bytes) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
    IF NOT include_binary AND CONTENT_BLOB_SNIFF_BINARY(blob_str) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
    LET out := empty list
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
    # How: Regex line accumulation over UTF8_EACH_LINE_CHOMP — same row shape as file regex branch.
    FOR each line L with 1-based index N from UTF8_EACH_LINE_CHOMP(blob_str) DO
      IF re MATCHES_LINE L THEN append { line_number: N, line: L } to out END IF
    END FOR
    RETURN out
  END IF
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # How: Literal blob path — byte-cap on BLOB_BYTE_SIZE then CONTENT_BLOB_SNIFF_BINARY before line loop (mirror MATCHES_IN_FILE_BODY literal gates).
  IF SKIP_CONTENT_SCAN_FOR_BYTE_CAP_ON_SIZE(sz, max_content_file_bytes) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
  IF NOT include_binary AND CONTENT_BLOB_SNIFF_BINARY(blob_str) THEN IF invert_match THEN RETURN nil ELSE RETURN empty list END IF END IF
  LET out := empty list
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  # How: Literal line iteration on blob — same smart_case / whole_word / substring rules as MATCHES_IN_FILE_BODY literal FOR loop.
  FOR each line L with 1-based index N from UTF8_EACH_LINE_CHOMP(blob_str) DO
    IF smart_case IS true THEN LET effective_sensitive := REGEXP_MATCH(q, POSIX_UPPERCLASS) ELSE LET effective_sensitive := case_sensitive END IF
    IF whole_word IS true THEN
      LET hit := WORD_BOUNDARY_LITERAL_REGEXP_MATCH(L, q, effective_sensitive)
    ELSE
      IF effective_sensitive IS true THEN
        LET hit := SUBSTRING_MATCH_LITERAL(L, q)
      ELSE
        LET hit := SUBSTRING_MATCH_LITERAL(DOWNCASE(L), DOWNCASE(q))
      END IF
    END IF
    IF hit THEN append { line_number: N, line: L } to out END IF
  END FOR
  RETURN out
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: Public file entry — union return type for orchestration ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] content_hits). inactive query → ArgumentError; non-regular-file → empty list; soft permission on read → :unreadable; else MATCHES_IN_FILE_BODY. whole_word ignored when regex true ([REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]).
FUNCTION MATCHES_IN_FILE(path, content_query, case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match, permission_behavior) -> list of maps OR nil OR :unreadable OR raises:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF NOT CONTENT_FILTER_ACTIVE(content_query) THEN RAISE ArgumentError END IF
  LET q := STRING(content_query)
  LET path_str := STRING(path)
  IF NOT regular_file_exists(path_str) THEN RETURN empty list END IF
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: TRY body delegates to MATCHES_IN_FILE_BODY; ENOENT → empty list; soft permission on read syscall → :unreadable for PATH_MATCHES_SEARCH_RUN orchestration ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).
  TRY
    RETURN CALL MATCHES_IN_FILE_BODY(path_str, q, case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match)
  CATCH Errno::ENOENT THEN RETURN empty list
  CATCH Errno::EACCES OR Errno::EPERM THEN IF permission_behavior IS warn_and_continue OR permission_behavior IS silent_skip THEN RETURN :unreadable ELSE RAISE END IF
  END TRY
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: Public blob entry — same keywords as MATCHES_IN_FILE except path; no ENOENT branch; soft permission still :unreadable when read policy applies to blob iteration.
FUNCTION MATCHES_IN_BLOB(blob_string, content_query, case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match, permission_behavior) -> list of maps OR nil OR :unreadable OR raises:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF NOT CONTENT_FILTER_ACTIVE(content_query) THEN RAISE ArgumentError END IF
  LET q := STRING(content_query)
  LET blob := STRING(blob_string)
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: TRY delegates to MATCHES_IN_STRING_BODY (git cat-file blob path); soft permission on iteration → :unreadable ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]).
  TRY
    RETURN CALL MATCHES_IN_STRING_BODY(blob, q, case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match)
  CATCH Errno::EACCES OR Errno::EPERM THEN IF permission_behavior IS warn_and_continue OR permission_behavior IS silent_skip THEN RETURN :unreadable ELSE RAISE END IF
  END TRY
END FUNCTION

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
# How: Cross-IMPL — TRAVERSE_FOR_SEARCH (IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT) yields file_path; caller pipeline CALLs FILE_NAME_TEXT_KEEP (IMPL-TREEGREP_FILENAME_TEXT_MATCH) when name filter active, then CALLs MATCHES_IN_FILE (this IMPL) when CONTENT_FILTER_ACTIVE.
COMPOSITION (composed_with IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT via SearchRoot.traverse_for_search):
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: ORDER — TRAVERSE_FOR_SEARCH yields paths; caller may CALL FILE_NAME_TEXT_KEEP then MATCHES_IN_FILE; VALIDATE ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]) precedes TRAVERSE in full runs but is outside this module. Dual-query :and/:or may use PATH_MATCHES_SEARCH_RUN ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]) instead of separate name-then-content callback wiring.
  ORDER: TRAVERSE_FOR_SEARCH (IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT) → for each file_path, caller pipeline (FILE_NAME_TEXT_KEEP if name query active) → (if CONTENT_FILTER_ACTIVE) CALL MATCHES_IN_FILE(this IMPL)
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: SHARED_DATA — same path string from walker to MATCHES_IN_FILE; content_query and matcher keywords from orchestrating caller.
  SHARED_DATA: file_path strings from traversal; content_query and matcher keywords from caller; same path string to MATCHES_IN_FILE as walker yielded
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: PRE — file_path under resolved effective_root from root pipeline ([IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]).
  PRE: file_path is regular file under effective_root from prior EFFECTIVE_SEARCH_ROOT / RESOLVE_EXPLICIT_SEARCH_ROOT
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: POST — active content query produces hit list, empty list, nil (invert suppressed scan), or :unreadable per MATCHES_IN_FILE; PATH_MATCHES_SEARCH_RUN applies CONTENT_PATH_PASSES_CONTENT_GATE ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).
  POST: inactive content query at module level — caller may still traverse; active query — see MATCHES_IN_FILE return union; suppressed invert scans return nil not treated as non-matching text at orchestration gate
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: ON failure — InvalidContentRegexError when regex compile fails; soft permission maps EACCES/EPERM to :unreadable; else syscall errors from stat/binread/line iteration PROPAGATE.
  ON failure: InvalidContentRegexError when regex compile fails; EACCES/EPERM → :unreadable when permission_behavior is warn_and_continue or silent_skip; other syscall errors propagate

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# How: Default-root pipeline — same callback contract after EFFECTIVE_SEARCH_ROOT and ATTACH_SUMMARY_SEARCH_ROOT.
COMPOSITION (composed_with IMPL-TREEGREP_DEFAULT_SEARCH_ROOT, IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT):
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: ORDER — EFFECTIVE_SEARCH_ROOT → ATTACH → TRAVERSE → same per-file MATCHES_IN_FILE contract as explicit-only composition slice.
  ORDER: EFFECTIVE_SEARCH_ROOT (IMPL-TREEGREP_DEFAULT_SEARCH_ROOT) → ATTACH_SUMMARY_SEARCH_ROOT → TRAVERSE_FOR_SEARCH (IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT) → same callback / MATCHES_IN_FILE contract as explicit-only composition
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: SHARED_DATA — single effective_root for summary and traversal ([IMPL-TREEGREP_DEFAULT_SEARCH_ROOT]).
  SHARED_DATA: One canonical effective_root; per-file paths and content options as explicit composition
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: PRE — EFFECTIVE_SEARCH_ROOT succeeded ([IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] ON failure).
  PRE: Successful EFFECTIVE_SEARCH_ROOT (see IMPL-TREEGREP_DEFAULT_SEARCH_ROOT ON failure)
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: POST — same hit visibility as partial composition; no traverse if root resolution failed.
  POST: Same hit visibility as explicit composition; no traversal when root resolution fails

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
# How: Cross-IMPL — IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH VALIDATE_SEARCH_RUN_QUERIES runs after ATTACH_SUMMARY_SEARCH_ROOT and before TRAVERSE_FOR_SEARCH so neither-query runs never invoke MATCHES_IN_FILE or wasteful traverse for that failure mode; this IMPL does not implement VALIDATE — caller orchestrates ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
COMPOSITION (composed_with IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH, IMPL-TREEGREP_DEFAULT_SEARCH_ROOT, IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT, IMPL-TREEGREP_FILENAME_TEXT_MATCH):
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: ORDER — validate then traverse; per path either sequential FILE_NAME_TEXT_KEEP then MATCHES_IN_FILE (legacy / name-content pipeline) or invoke PATH_MATCHES_SEARCH_RUN (SearchMatch) which delegates to those IMPLs ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] essence COMPOSITION).
  ORDER: EFFECTIVE_SEARCH_ROOT → ATTACH_SUMMARY_SEARCH_ROOT → VALIDATE_SEARCH_RUN_QUERIES (IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH) → TRAVERSE_FOR_SEARCH (IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT) → per file_path FILE_NAME_TEXT_KEEP (IMPL-TREEGREP_FILENAME_TEXT_MATCH) when name active → MATCHES_IN_FILE (this IMPL) when CONTENT_FILTER_ACTIVE
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: SHARED_DATA — SearchRoot + SearchRun + queries + matcher option maps; PATH_MATCHES_SEARCH_RUN shares same data when used ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).
  SHARED_DATA: SearchRoot + SearchRun orchestration (lib/treegrep/search_root.rb, lib/treegrep/search_run.rb); queries and flags from caller
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: PRE — EFFECTIVE_SEARCH_ROOT succeeded; VALIDATE passed (≥ one active query) per [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH].
  PRE: EFFECTIVE_SEARCH_ROOT succeeded; VALIDATE_SEARCH_RUN_QUERIES did not raise (at least one of name or content query active after strip)
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: POST — neither-query runs never reach TRAVERSE; MATCHES_IN_FILE only when CONTENT_FILTER_ACTIVE (or inside PATH_MATCHES_SEARCH_RUN).
  POST: Neither-query runs do not reach TRAVERSE; content scan uses MATCHES_IN_FILE only when content active
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: ON failure — EmptySearchQueriesError before traverse ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]); InvalidContentRegexError from this IMPL; resolver errors per missing/directory IMPLs.
  ON failure: EmptySearchQueriesError (IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH) before traverse; InvalidContentRegexError (this IMPL) when regex compile fails; resolver errors unchanged (IMPL-TREEGREP_MISSING_SEARCH_ROOT / IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY)
