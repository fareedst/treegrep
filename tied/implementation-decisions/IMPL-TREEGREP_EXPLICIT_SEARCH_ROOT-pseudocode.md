# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# Summary: Canonicalize a non-empty user root and traverse only under that directory via a typed callback.

# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# S11 E2E boundary: none in repository (no bin/, no UI); not e2e_only — coverage is unit and composition only.

# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# How: Document composed pipeline with default-root IMPL: delegation order, shared canonicalization, and pre/post for resolution vs traversal.
COMPOSITION (composed_with IMPL-TREEGREP_DEFAULT_SEARCH_ROOT, IMPL-TREEGREP_MISSING_SEARCH_ROOT, IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY):
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: Cross-IMPL — IMPL-TREEGREP_DEFAULT_SEARCH_ROOT dispatches non-empty paths into RESOLVE_EXPLICIT_SEARCH_ROOT here; IMPL-TREEGREP_MISSING_SEARCH_ROOT documents ENOENT mapping inside this resolver; IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY documents directory guard after realpath; single Ruby method resolve_explicit_search_root implements the three concerns in order (expand → realpath → missing rescue → directory check).
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: ORDER — RESOLVE_EXPLICIT_SEARCH_ROOT inside EFFECTIVE_SEARCH_ROOT non-empty branch; ATTACH_SUMMARY_SEARCH_ROOT ([IMPL-TREEGREP_DEFAULT_SEARCH_ROOT]) then TRAVERSE_FOR_SEARCH (this IMPL) on success only.
  ORDER: RESOLVE_EXPLICIT_SEARCH_ROOT runs inside EFFECTIVE_SEARCH_ROOT when user_root_path is non-empty (after strip); when the caller follows IMPL-TREEGREP_DEFAULT_SEARCH_ROOT, ATTACH_SUMMARY_SEARCH_ROOT runs next, then TRAVERSE_FOR_SEARCH with that effective_root (no attach or traverse on resolution failure).
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: SHARED_DATA — one search_root.rb; shared CANONICAL_DIRECTORY_PATH and InvalidSearchRootError with default, missing, directory IMPLs.
  SHARED_DATA: lib/treegrep/search_root.rb; CANONICAL_DIRECTORY_PATH must match default IMPL cwd branch; InvalidSearchRootError shared with missing/directory slices.
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: PRE — RESOLVE needs non-empty user_root_path and absolute process_cwd from EFFECTIVE_SEARCH_ROOT; TRAVERSE needs canonical directory effective_root.
  PRE: For RESOLVE_EXPLICIT_SEARCH_ROOT, user_root_path is non-empty; process_cwd is absolute directory. For TRAVERSE_FOR_SEARCH, effective_root is already a canonical absolute directory.
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: POST — resolver returns directory or raises; traversal yields regular files under root only to match_callback ([REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]).
  POST: Resolution yields canonical directory or error; traversal invokes match_callback only for paths strictly under effective_root.
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: ON resolution_failure — caller must not ATTACH or TRAVERSE ([IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] collision); errno mapping per missing/directory IMPLs or PROPAGATE.
  ON resolution_failure: Caller following IMPL-TREEGREP_DEFAULT_SEARCH_ROOT must not run ATTACH_SUMMARY_SEARCH_ROOT or TRAVERSE_FOR_SEARCH; failures map per [IMPL-TREEGREP_MISSING_SEARCH_ROOT], [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY], or propagate errno per CONTRACT RESOLVE_EXPLICIT_SEARCH_ROOT.

DATA:
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Path primitives aligned with default IMPL so cwd and explicit roots canonicalize consistently (one CANONICAL_DIRECTORY_PATH in lib/treegrep/search_root.rb).
  Primitives (map to language stdlib in code; shared with IMPL-TREEGREP_DEFAULT_SEARCH_ROOT):
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: Declarations only — same token set as DATA header above; primitives shared with default-root IMPL for path parity.
    EXPAND_PATH(user: path_string, base: absolute_directory_path) -> path_string
      # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
      # How: Platform expand (e.g. Ruby File.expand_path); resolves . and ..; absolute user unchanged.
    CANONICAL_DIRECTORY_PATH(p: path_string) -> (absolute_path | error)
      # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
      # How: Same as IMPL-TREEGREP_DEFAULT_SEARCH_ROOT: realpath for an existing path (file or directory); fails if missing; explicit resolver then enforces directory ([IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY]).
    IS_DIRECTORY(p: absolute_path) -> boolean
      # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
      # How: True when canonical path is a directory (after symlink resolution per platform).
    DEPTH_FIRST_UNDER(root: absolute_directory_path) -> iterable of path_string
      # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
      # How: Regular files only under root, depth-first (Find.find + File.file? in Ruby); ordering among siblings is implementation-defined unless a REQ specifies. Permission-denied or unreadable directories during traversal are out of scope for current REQs — behavior awaits a future permission/traversal REQ (no conflicting policy asserted here).

CONTRACT RESOLVE_EXPLICIT_SEARCH_ROOT:
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: Contract for explicit root resolution; error mapping for missing path and non-directory delegated to sibling IMPLs (same Ruby function).
  INPUT: user_root_path: non-empty string; process_cwd: absolute_directory_path (nil rejected at FUNCTION EFFECTIVE_SEARCH_ROOT entry before delegation [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] S09.GREEN)
  OUTPUT: (absolute_directory_path | error)
  ON error: not_found → [IMPL-TREEGREP_MISSING_SEARCH_ROOT] InvalidSearchRootError naming user_root_path; not_directory → [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] InvalidSearchRootError stating directory required; other errno propagate until refined by future REQs

FUNCTION RESOLVE_EXPLICIT_SEARCH_ROOT(user_root_path, process_cwd) -> (absolute_directory_path | error):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Expand user path against cwd (Ruby File.expand_path semantics) then canonicalize existing path.
  LET joined := EXPAND_PATH(user_root_path, process_cwd)
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Ruby File.expand_path(user_root_path.to_s, process_cwd.to_s) returns a path string for normal String inputs (current code); no separate join_failed branch. If expand_path raises (abnormal per platform/stdlib), PROPAGATE until a REQ maps that failure.
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Canonicalize expanded path with shared DATA CANONICAL_DIRECTORY_PATH (one File.realpath helper in lib/treegrep/search_root.rb, same behavior as default-root cwd branch); downstream errno and directory policy split per sibling IMPL comments.
  LET canonical := CANONICAL_DIRECTORY_PATH(joined)
  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # How: ENOENT / missing final component → typed error with user_root_path in message; see IMPL-TREEGREP_MISSING_SEARCH_ROOT.
  ON not_found RAISE InvalidSearchRootError WITH message identifying user_root_path
  ON other_error PROPAGATE
  # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: Resolved symlink targets included in canonical; require File.directory?(canonical) or fail with directory-required message.
  IF NOT IS_DIRECTORY(canonical) THEN
    # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
    # How: Directory-required branch; same error type as missing-path for caller uniformity ([IMPL-TREEGREP_MISSING_SEARCH_ROOT] pattern).
    RAISE InvalidSearchRootError WITH message stating directory required AND identifying user_root_path
  END IF
  RETURN canonical

CONTRACT TRAVERSE_FOR_SEARCH:
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Callback-driven enumeration contract for search matching.
  INPUT: effective_root: absolute_directory_path; match_callback: PROCEDURE(file_path: path_string) -> void
  OUTPUT: none
  CONTROL: Callback exceptions propagate to caller unless a future REQ wraps traversal.

PROCEDURE TRAVERSE_FOR_SEARCH(effective_root, match_callback):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Depth-first visit; subtree-only; callback receives regular files only (directories skipped), matching traverse_for_search in code.
  FOR each file_path IN DEPTH_FIRST_UNDER(effective_root) DO
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: Dispatch each enumerated file path to the matcher.
    INVOKE match_callback(file_path)
  END FOR

# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
# How: LIST_DIRECTORY_ERRORS — maps to SearchRoot.directory_child_names_or_nil; rescue only Dir.children errno set; recursive descent stays in search_find_each outside this TRY so TRAVERSE_FILE_TIME_GATE callback re-raises propagate to the caller ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [PROC-IMPL_PSEUDOCODE_TOKENS]).
FUNCTION DIRECTORY_CHILD_NAMES_OR_NIL(dir_path, encoding, ignore_error) -> (child_names | nil):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  TRY RETURN LIST_DIR_CHILDREN(dir_path, encoding)
  CATCH ENOENT OR EACCES OR ENOTDIR OR ELOOP OR ENAMETOOLONG:
    RAISE UNLESS ignore_error
    RETURN nil
  END TRY
END FUNCTION

# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# How: Phase G [PROC-IMPL_CODE_TEST_SYNC] — COMPOSITION TRAVERSE_LISTING_WALK: traverse_for_search CALLs search_find_each; walk CALLs DIRECTORY_CHILD_NAMES_OR_NIL for each directory before recursing — LIST_DIRECTORY_ERRORS errno rescue isolated from match_callback ([PROC-IMPL_PSEUDOCODE_TOKENS]).
