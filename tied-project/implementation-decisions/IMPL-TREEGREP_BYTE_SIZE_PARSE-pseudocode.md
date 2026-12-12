# [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
# Summary: Parse human byte cap strings to Integer; 0 means no cap for CLI forwarding; invalid input raises for IMPL-TREEGREP_CLI OptionParser to map to usage exit.
# S11 E2E boundary: byte_size_parse_test.rb, cli_byte_size_parse_composition_test.rb; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] Phase H).

# [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
# How: PARSE_CAP — called only from IMPL-TREEGREP_CLI when parsing --max-content-file-bytes / --max-content-size; no other IMPL depends on this module.
FUNCTION PARSE_CAP(str) -> Integer:
  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: parse byte cap string to Integer; 0 means unlimited for CLI forwarding.
  Contract:
    INPUT: str — String byte cap token (may include IEC suffix or reserved unlimited word)
    OUTPUT: Integer bytes; 0 means unlimited (caller omits max_content_file_bytes keyword)
    PRE: str is a String (may be empty or malformed — handled below)
    POST: returned Integer is non-negative; reserved unlimited words yield 0
    EFFECTS: Pure computation — no I/O or mutation
    DATA_TRANSITION: str→Integer bytes (or 0 for unlimited); invalid input→RAISE
    FAILURE_MODES: EMPTY_INPUT; NEGATIVE_DECIMAL; INVALID_SUFFIX; UNRECOGNIZED_FORMAT
  # How: reject empty after strip.
  IF strip empty THEN RAISE EMPTY_INPUT END IF
  # How: reserved words for unlimited / no cap (CLI forwards omit keyword).
  IF lower in unlimited, none THEN RETURN 0 END IF
  # How: negative bare decimal string — RAISE; message includes "negative" for usage diagnostics.
  IF bare string matches -\d+ THEN RAISE NEGATIVE_DECIMAL END IF
  # How: decimal integer bytes without suffix.
  IF all digits THEN RETURN Integer(str) END IF
  # How: binary IEC suffix — longest match first (K/M/G/T and KiB/MiB/… variants).
  FOR suffix in SORTED_SUFFIXES:
    IF str endswith suffix THEN RETURN num * MULTIPLIER[suffix] END IF
  # How: suffix not recognized — caller maps to usage error.
  RAISE UNRECOGNIZED_FORMAT
END FUNCTION
