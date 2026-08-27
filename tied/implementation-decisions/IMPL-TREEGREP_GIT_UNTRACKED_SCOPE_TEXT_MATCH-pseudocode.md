# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
# Summary: GIT_UNTRACKED_RELATIVE_PATHS_SET; subprocess failure on ls-files → NotAGitRepositoryError; gate before depth/extension/hidden/time ([REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]).
# S11 E2E boundary: none — git ls-files --others subprocess and SearchRun→SearchRoot wiring are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).
# How: Contract lines below — same IMPL/ARCH/REQ as top; spell INPUT/OUTPUT/DATA/CONTROL for this fragment and anchor ordering to hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH for match_callback and pre-gates.
# Contract (fragment; full traverse ordering and match_callback in hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH):
# INPUT: search_root_expanded (expanded traverse root); walk yields candidate paths; git_scope_n from hub VALIDATE_GIT_SCOPE; root is effective_root for set load
# OUTPUT: When git_scope_n is :untracked, (untracked_set, git_toplevel) from GIT_UNTRACKED_RELATIVE_PATHS_SET once; per file either CONTINUE (skip) or fall through to hub subsequent gates then match_callback ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH])
# DATA: untracked_set (Set of repo-relative forward-slash paths), git_toplevel (absolute string), rel_git per file candidate
# CONTROL: This fragment’s membership gate runs only when untracked_set is non-nil, after hub directory prune / regular-file / symlink-file-skip rules and before depth/extension/hidden/time/permission ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH])

# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL — no duplicate body; canonical GIT_REPOSITORY_TOPLEVEL defined in hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]); fragment depends on hub for one subprocess algorithm shared by all git_scope builders. [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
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
  (see hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH)

# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# How: ls-files --others --exclude-standard -z via GIT_OPEN3_ENV (shared with hub GIT_REPOSITORY_TOPLEVEL); non-success → NotAGitRepositoryError ([REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
FUNCTION GIT_UNTRACKED_RELATIVE_PATHS_SET(search_root_expanded) -> (Set, toplevel_path):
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
  CALL git -C top ls-files --others --exclude-standard -z WITH ENV GIT_OPEN3_ENV
  RAISE NotAGitRepositoryError ON git exit non-success
  RETURN (split NUL to Set omitting empties, top)

# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL — same algorithm as hub GIT_PATH_RELATIVE_TO_TOPLEVEL; no second implementation ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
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
  (expand path and toplevel; relative_path_from; cleanpath; reject .. prefix; forward slashes; ArgumentError → nil)
END FUNCTION

# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
PROCEDURE TRAVERSE_FOR_SEARCH_untracked_fragment:
  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  # How: Hub TRAVERSE uses ELSIF; only untracked_set non-nil when scope is :untracked; then depth, extension, hidden, time per sibling IMPLs.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IS :untracked THEN (untracked_set, git_toplevel) := GIT_UNTRACKED_RELATIVE_PATHS_SET(root) END IF
  FOR each file path FROM walk:
    IF untracked_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT untracked_set.contains(rel_git)
    END IF
    APPLY subsequent gates per hub
