# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# Summary: Resolve effective search root from optional user path or cwd, then expose it on the run summary.

# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# S11 E2E boundary: none in repository (no bin/, no UI); not e2e_only — coverage is unit and composition only.

# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# How: Document composed pipeline with explicit-root IMPL: call order, shared module path, and caller pre/post conditions.
COMPOSITION (composed_with IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT):
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: Cross-IMPL — this IMPL owns EFFECTIVE_SEARCH_ROOT dispatch and ATTACH_SUMMARY_SEARCH_ROOT; IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT owns RESOLVE_EXPLICIT_SEARCH_ROOT and TRAVERSE_FOR_SEARCH. RESOLVE_EXPLICIT_SEARCH_ROOT realizes [IMPL-TREEGREP_MISSING_SEARCH_ROOT] (ENOENT → InvalidSearchRootError) and [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] (non-directory canonical) in the same Ruby method — no duplicate traversal or second resolver entry point.
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: ORDER — caller parses options then CALL EFFECTIVE_SEARCH_ROOT (this IMPL) then ATTACH_SUMMARY_SEARCH_ROOT then TRAVERSE_FOR_SEARCH ([IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]); same effective_root string for summary and walker ([PROC-IMPL_PSEUDOCODE_TOKENS] composition).
  ORDER: Parse options → EFFECTIVE_SEARCH_ROOT → (on success) ATTACH_SUMMARY_SEARCH_ROOT → TRAVERSE_FOR_SEARCH (explicit IMPL) using the same effective_root.
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: SHARED_DATA — one module lib/treegrep/search_root.rb; CANONICAL_DIRECTORY_PATH must match explicit IMPL (single realpath helper); one effective_root for ATTACH and TRAVERSE.
  SHARED_DATA: lib/treegrep/search_root.rb; CANONICAL_DIRECTORY_PATH semantics must match IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT; one effective_root for summary and traversal.
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: PRE — caller supplies user_root_path and process_cwd; process_cwd absolute directory from runtime; validate_process_cwd! rejects nil before any realpath ([REQ-TREEGREP_DEFAULT_SEARCH_ROOT]).
  PRE: user_root_path and process_cwd supplied by caller; process_cwd is absolute directory path from runtime (e.g. Dir.pwd); nil process_cwd rejected at FUNCTION EFFECTIVE_SEARCH_ROOT entry via PROCEDURE validate_process_cwd! (no downstream steps).
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: POST — on success effective_root canonical directory; run_summary.effective_search_root is DISPLAY_PATH(effective_root) for downstream traverse and UI.
  POST: On success, effective_root is canonical absolute directory; run_summary.effective_search_root equals DISPLAY_PATH(effective_root).
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: ON failure — no ATTACH or TRAVERSE (pipeline collision); default-branch and explicit resolver share InvalidSearchRootError mapping per sibling IMPLs.
  ON failure: Do not invoke ATTACH_SUMMARY_SEARCH_ROOT or TRAVERSE_FOR_SEARCH — no effective_root (includes nil process_cwd → InvalidSearchRootError from validate_process_cwd!; existing process_cwd path that is not a directory → InvalidSearchRootError from validate_process_cwd! before realpath; default-branch Errno::ENOENT on CANONICAL_DIRECTORY_PATH(process_cwd) → InvalidSearchRootError; other errno from default-branch realpath propagate unchanged — parity with RESOLVE_EXPLICIT_SEARCH_ROOT ON other_error PROPAGATE; errors from RESOLVE_EXPLICIT_SEARCH_ROOT; missing/directory slices [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] surface via that resolver).

DATA:
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Shared path primitives and reference to explicit IMPL resolver for delegation; CANONICAL_DIRECTORY_PATH matches IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT (one realpath helper in code).
  Primitives (map to language stdlib in code; behavior fixed across IMPLs):
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: Declarations only; same REQ/ARCH/IMPL set as DATA header above.
    CANONICAL_DIRECTORY_PATH(p: path_string) -> (absolute_path | error)
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
      # How: Platform realpath (or equivalent): resolves ., .., and symlinks for an existing path (file or directory); fails if the path does not exist. Default-root branch passes process_cwd (a directory). Explicit resolver passes expanded path; directory requirement is enforced after success ([IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY]).
    DISPLAY_PATH(p: absolute_directory_path) -> string
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
      # How: Stable string for summaries (usually same as canonical path).
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: Cross-IMPL dependency — procedure body and error slices live in IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT (RESOLVE_EXPLICIT_SEARCH_ROOT); composed with IMPL-TREEGREP_MISSING_SEARCH_ROOT and IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY inside that function.
    RESOLVE_EXPLICIT_SEARCH_ROOT — defined in IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT; uses EXPAND_PATH then CANONICAL_DIRECTORY_PATH then IS_DIRECTORY.
    TRIM_TO_EMPTY(user_root_path: optional string) -> boolean
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
      # How: True when user_root_path is absent or its string form is empty after leading/trailing whitespace strip (Ruby empty_user_root?); REQ boundary — whitespace-only means default root.
    EXISTS(p: path_string) -> boolean
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
      # How: True when the host filesystem has a file or directory at p (Ruby File.exist?); validate_process_cwd! uses EXISTS && !IS_DIRECTORY to reject file-as-cwd without consuming missing-cwd ENOENT in default_branch_effective_root.

CONTRACT EFFECTIVE_SEARCH_ROOT:
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Input/output contract for callers composing the search pipeline.
  INPUT: user_root_path: optional string (nil, empty, or whitespace-only after strip → default-root branch); process_cwd: path_string (absolute directory path from runtime, e.g. Dir.pwd); nil process_cwd is invalid caller input
  OUTPUT: (absolute_directory_path | error)
  CONTROL: No shell-alias or bare env-var expansion in paths ([REQ-TREEGREP_DEFAULT_SEARCH_ROOT] out of scope).
  ON invalid process_cwd: nil → RAISE InvalidSearchRootError WITH message identifying process_cwd precondition (before branch on user_root_path; avoids raw TypeError from stdlib realpath); existing path that is not a directory (e.g. file) → RAISE InvalidSearchRootError WITH message identifying process_cwd (before default branch; avoids RETURN of file path as effective_root) [S09.GREEN]

FUNCTION EFFECTIVE_SEARCH_ROOT(user_root_path, process_cwd) -> (absolute_directory_path | error):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: CALL validate_process_cwd! first (PROCEDURE below; Ruby private_class_method); then branch on empty vs non-empty user root (after strip); matches REQ-TREEGREP_DEFAULT_SEARCH_ROOT boundary (whitespace-only = no root). Propagate errors unchanged from either branch.
  CALL validate_process_cwd!(process_cwd)
  IF user_root_path IS absent OR TRIM_TO_EMPTY(user_root_path) THEN
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: Default-root branch; Ruby default_branch_effective_root(process_cwd) implements CANONICAL_DIRECTORY_PATH(process_cwd) with rescue only for Errno::ENOENT (same primitive as explicit IMPL for path parity).
    TRY
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
      # How: Successful realpath on process_cwd returns absolute directory path; non-ENOENT errors propagate like RESOLVE_EXPLICIT_SEARCH_ROOT after CANONICAL_DIRECTORY_PATH(joined).
      RETURN CANONICAL_DIRECTORY_PATH(process_cwd)
    ON Errno::ENOENT
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
      # How: Missing cwd path → InvalidSearchRootError naming process_cwd (message pattern shared with missing explicit root slice).
      RAISE InvalidSearchRootError WITH message identifying process_cwd
    ON other_error
      # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
      # How: Same propagation policy as explicit resolver ON other_error PROPAGATE after CANONICAL_DIRECTORY_PATH.
      PROPAGATE
    END TRY
  ELSE
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: Delegate non-empty path to explicit resolver; return its result or error as-is.
    RETURN RESOLVE_EXPLICIT_SEARCH_ROOT(user_root_path, process_cwd)
  END IF

PROCEDURE validate_process_cwd!(process_cwd):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: CONTRACT EFFECTIVE_SEARCH_ROOT ON invalid process_cwd; Ruby validate_process_cwd! — rejects nil and rejects existing non-directory path (File.exist? && !File.directory?); missing process_cwd path not validated here (ENOENT remains default-branch / explicit resolver).
  IF process_cwd IS nil THEN
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: Typed failure for invalid caller input; same exception class as resolution failures (InvalidSearchRootError).
    RAISE InvalidSearchRootError WITH "process_cwd must be an absolute directory path (was nil)"
  END IF
  IF EXISTS(process_cwd) AND NOT IS_DIRECTORY(process_cwd) THEN
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: CONTRACT INPUT — process_cwd must name a directory when it exists; file (or other non-dir) cannot anchor default-root or expand explicit paths.
    RAISE InvalidSearchRootError WITH message identifying process_cwd as not a directory
  END IF

CONTRACT ATTACH_SUMMARY_SEARCH_ROOT:
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Documents summary mutation for successful runs only.
  INPUT: run_summary: map; effective_root: absolute_directory_path
  OUTPUT: run_summary with key effective_search_root set

PROCEDURE ATTACH_SUMMARY_SEARCH_ROOT(run_summary, effective_root):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Persist the same path string used for traversal into the run summary.
  SET run_summary.effective_search_root TO DISPLAY_PATH(effective_root)
