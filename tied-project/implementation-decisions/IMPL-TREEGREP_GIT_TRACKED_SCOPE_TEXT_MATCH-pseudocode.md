# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# Summary: Hub for VALIDATE_GIT_SCOPE, shared GIT_REPOSITORY_TOPLEVEL / GIT_PATH_RELATIVE_TO_TOPLEVEL, TRAVERSE_FOR_SEARCH Git gate ordering (elsif: at most one scope set); subprocess failures raise typed errors ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).
# S11 E2E boundary: none — git subprocesses, SearchRun.validate_git_scope! entry (TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE), and temp repos are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]).
# Composition: SearchRoot.traverse_for_search — after VALIDATE_GIT_SCOPE at most one scope *set is non-nil (mutually exclusive elsif); git_toplevel from that load; per-file git gate runs before depth/extension/hidden/time/permission ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS]). Shared data: rel_git string from GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel); pre: symlink file skip when follow_symlinks false; post: match_callback only if all gates pass.
# Cross-IMPL: Fragment IMPLs (untracked, staged, …) document scope-specific set builders; this hub owns the single TRAVERSE ordering and VALIDATE_GIT_SCOPE. VALIDATE_INCLUDE_DELETED / VALIDATE_INCLUDE_RENAMED mirror IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH and IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH — keep identical ([PROC-IMPL_CODE_TEST_SYNC]).
# How: Contract — INPUT/OUTPUT/DATA/CONTROL lines spell hub traverse and helper I/O; subprocess failures raise NotAGitRepositoryError or typed SearchRun errors ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).
# Contract:
# INPUT: git_scope, commit_ref, commit_range, include_deleted, include_renamed, effective_root, traverse kwargs, walk paths from depth_first_walk(effective_root) (walk mechanics — IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT])
# OUTPUT: git_scope_n normalized symbol or RAISE from VALIDATE_GIT_SCOPE; when git_scope active, one (Set, toplevel_path) from scope-specific builder; per candidate file rel_git forward-slash string or nil from GIT_PATH_RELATIVE_TO_TOPLEVEL; traverse side effect invoke match_callback(path) once per eligible regular file after all gates; max_results cap and break live in SearchRun composition when present ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH])
# DATA: tracked_set OR untracked_set OR … OR commit_range_set — at most one non-nil after mutually exclusive elsif load; git_toplevel from that load; rel_git per file
# CONTROL: Ordering — directory prune and hidden/exclude-dir rules; regular file only; symlink file skip when follow_symlinks false; then Git membership elsif chain; then min_depth, max_depth, include_extensions, exclude_extensions, hidden, time_bounds, permission_behavior per sibling IMPLs; directory read / permission edge behavior — [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]

# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# How: VALIDATE_GIT_SCOPE — single canonical branch table in hub; emits git_scope_n for every supported scope; sibling fragment IMPLs must not duplicate branches ([REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
FUNCTION VALIDATE_GIT_SCOPE(git_scope, commit_ref, commit_range):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope IS nil OR :all THEN RETURN nil END IF
  IF git_scope IS :tracked THEN RETURN :tracked END IF
  IF git_scope IS :untracked THEN RETURN :untracked END IF
  IF git_scope IS :staged THEN RETURN :staged END IF
  IF git_scope IS :modified_unstaged THEN RETURN :modified_unstaged END IF
  IF git_scope IS :staged_and_modified THEN RETURN :staged_and_modified END IF
  IF git_scope IS :specific_commit THEN
    RAISE MissingGitCommitRefError IF STRIP(commit_ref) IS EMPTY
    RETURN :specific_commit
  END IF
  IF git_scope IS :commit_range THEN
    RAISE MissingGitCommitRangeError IF STRIP(commit_range) IS EMPTY
    RETURN :commit_range
  END IF
  RAISE InvalidGitScopeError

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
# How: Duplicate of IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH VALIDATE_INCLUDE_DELETED — must stay in sync ([PROC-IMPL_CODE_TEST_SYNC]). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
FUNCTION VALIDATE_INCLUDE_DELETED(include_deleted):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF include_deleted IS nil OR false THEN RETURN false END IF
  IF include_deleted IS true THEN RETURN true END IF
  RAISE InvalidSearchRunOptionError

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
# How: Duplicate of IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH VALIDATE_INCLUDE_RENAMED — must stay in sync ([PROC-IMPL_CODE_TEST_SYNC]). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
FUNCTION VALIDATE_INCLUDE_RENAMED(include_renamed):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF include_renamed IS nil OR true THEN RETURN true END IF
  IF include_renamed IS false THEN RETURN false END IF
  RAISE InvalidSearchRunOptionError

# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
# How: Shared GIT_REPOSITORY_TOPLEVEL — Open3 with SearchRoot GIT_OPEN3_ENV (GIT_TERMINAL_PROMPT=0); git -C search_root rev-parse --show-toplevel; empty or non-success → NotAGitRepositoryError; fragment IMPLs reference same algorithm ([IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
FUNCTION GIT_REPOSITORY_TOPLEVEL(search_root_expanded) -> toplevel_path:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  CALL git -C search_root_expanded rev-parse --show-toplevel WITH ENV GIT_OPEN3_ENV
  RAISE NotAGitRepositoryError ON non-success OR empty stdout
  RETURN File.expand_path(stdout stripped)

# How: ls-files -z at toplevel via GIT_OPEN3_ENV; non-success → NotAGitRepositoryError (e.g. git ls-files failed); split NUL into Set ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
FUNCTION GIT_TRACKED_RELATIVE_PATHS_SET(search_root_expanded) -> (Set, toplevel_path):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  top := GIT_REPOSITORY_TOPLEVEL(search_root_expanded)
  CALL git -C top ls-files -z WITH ENV GIT_OPEN3_ENV
  RAISE NotAGitRepositoryError ON git exit non-success
  RETURN (split output by NUL to Set omitting empties, top)

# How: Expand path and toplevel; Pathname relative_path_from; cleanpath; if relative starts with ".." RETURN nil; normalize backslashes to "/"; ON ArgumentError RETURN nil ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
FUNCTION GIT_PATH_RELATIVE_TO_TOPLEVEL(path, toplevel_expanded) -> string or nil:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  p := expand_path(path); top := expand_path(toplevel_expanded)
  rel := pathname_relative_path_from(p, top).cleanpath as string
  IF rel starts_with ".." THEN RETURN nil END IF
  RETURN rel with backslashes replaced by "/"
  ON ArgumentError RETURN nil

# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# How: Phase G composition — TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE: SearchRoot.traverse_for_search forwards git_scope, commit_ref, commit_range to SearchRun.validate_git_scope! (same contract as VALIDATE_GIT_SCOPE below); all supported git scopes before set load ([PROC-IMPL_CODE_TEST_SYNC] Phase G; three-way alignment [PROC-AGENT_REQ_CHECKLIST] S09.SYNC). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
PROCEDURE TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE(git_scope, commit_ref, commit_range):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  RETURN CALL SearchRun.validate_git_scope!(git_scope, commit_ref: commit_ref, commit_range: commit_range)

# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# How: TRAVERSE_FOR_SEARCH — orchestrates fragment set builders and per-file Git gate. Ordering: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE (SearchRun.validate_git_scope!) → (optional) VALIDATE_INCLUDE_* for commit scopes only → mutually exclusive elsif loads exactly one Set + git_toplevel via invoke GIT_TRACKED_RELATIVE_PATHS_SET (this IMPL) OR invoke GIT_UNTRACKED_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]) OR GIT_STAGED_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]) OR GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]) OR GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]) OR GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]) OR GIT_COMMIT_RANGE_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]). Shared DATA: same git_toplevel for path mapping. PRE (walk body): directory prune; regular file only; symlink file skip when follow_symlinks false. POST: per-file elsif Git membership using GIT_PATH_RELATIVE_TO_TOPLEVEL; then sibling gates; invoke match_callback(path). [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
PROCEDURE TRAVERSE_FOR_SEARCH(..., git_scope: nil, commit_ref: nil, commit_range: nil, include_deleted: nil, include_renamed: nil):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  git_scope_n := TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE(git_scope, commit_ref, commit_range)
  IF git_scope_n IS :specific_commit OR git_scope_n IS :commit_range THEN
    include_deleted_flag := VALIDATE_INCLUDE_DELETED(include_deleted)
    include_renamed_flag := VALIDATE_INCLUDE_RENAMED(include_renamed)
  ELSE
    include_deleted_flag := false
    include_renamed_flag := false
  END IF
  IF git_scope_n IS :tracked THEN (tracked_set, git_toplevel) := GIT_TRACKED_RELATIVE_PATHS_SET(root)
  ELSE IF git_scope_n IS :untracked THEN (untracked_set, git_toplevel) := GIT_UNTRACKED_RELATIVE_PATHS_SET(root)
  ELSE IF git_scope_n IS :staged THEN (staged_set, git_toplevel) := GIT_STAGED_RELATIVE_PATHS_SET(root)
  ELSE IF git_scope_n IS :modified_unstaged THEN (modified_unstaged_set, git_toplevel) := GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET(root)
  ELSE IF git_scope_n IS :staged_and_modified THEN (staged_and_modified_set, git_toplevel) := GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET(root)
  ELSE IF git_scope_n IS :specific_commit THEN (specific_commit_set, git_toplevel) := GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET(root, STRIP(commit_ref), include_deleted_flag, include_renamed_flag)
  ELSE IF git_scope_n IS :commit_range THEN (commit_range_set, git_toplevel) := GIT_COMMIT_RANGE_RELATIVE_PATHS_SET(root, STRIP(commit_range), include_deleted_flag, include_renamed_flag)
  END IF
  FOR each path FROM depth_first_walk(effective_root):
    IF directory THEN prune dirs per exclude/hidden rules END IF
    IF NOT regular file THEN CONTINUE END IF
    IF NOT follow_symlinks AND path is symlink file THEN CONTINUE END IF
    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # How: Per-file Git membership elsif — rel_git shared; each branch enforces the REQ for that scope when its Set is active (untracked branch pairs with [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] and IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH path set).
    IF tracked_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT tracked_set.contains(rel_git)
    ELSE IF untracked_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT untracked_set.contains(rel_git)
    ELSE IF staged_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT staged_set.contains(rel_git)
    ELSE IF modified_unstaged_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT modified_unstaged_set.contains(rel_git)
    ELSE IF staged_and_modified_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT staged_and_modified_set.contains(rel_git)
    ELSE IF specific_commit_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT specific_commit_set.contains(rel_git)
    ELSE IF commit_range_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT commit_range_set.contains(rel_git)
    END IF
    APPLY min_depth, max_depth, include_extensions, exclude_extensions, hidden, time_bounds, permission_behavior per sibling IMPLs
    CALL match_callback(path)
