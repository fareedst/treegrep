# [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
# Summary: Union staged_set and modified_unstaged_set; second GIT call uses same repo — toplevel from first call; any subprocess failure raises from callee ([REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]).
# S11 E2E boundary: none — git diff --cached and git diff --name-only subprocesses and SearchRun→SearchRoot wiring (validate_git_scope!, TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE) are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
# How: Contract supplement (S06.4 [PROC-AGENT_REQ_CHECKLIST]) — explicit INPUT/OUTPUT; callees normative in sibling IMPLs; GIT_PATH in hub ([PROC-IMPL_CODE_TEST_SYNC]).
# CONTRACT:
#   GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET — INPUT: search_root_expanded (string). OUTPUT: (path_set Set union of staged and WT-vs-index paths, toplevel_path string from staged call).
#   TRAVERSE_FOR_SEARCH_staged_and_modified_fragment — INPUT: git_scope_n, root, walk file paths, hub-loaded staged_and_modified_set and git_toplevel. OUTPUT: filter then APPLY subsequent gates; walk stat/permission errors per hub TRAVERSE_FOR_SEARCH and permission_behavior REQs ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
# How: Union builder — ORDER: staged subprocess first (defines toplevel), then modified_unstaged subprocess; SHARED: same search_root_expanded; POST: single Set union for one traverse gate ([REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
FUNCTION GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET(search_root_expanded) -> (Set, toplevel_path):
  # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  # How: GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # How: invoke sibling GIT_STAGED_RELATIVE_PATHS_SET — implements IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH; supplies top for union ([REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]).
  (staged_set, top) := GIT_STAGED_RELATIVE_PATHS_SET(search_root_expanded)
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # How: invoke sibling GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET — implements IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH; discard duplicate toplevel ([REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]).
  (wt_set, _) := GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET(search_root_expanded)
  RETURN (staged_set UNION wt_set, top)

# [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL stub — GIT_PATH_RELATIVE_TO_TOPLEVEL normative in hub ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_PATH_RELATIVE_TO_TOPLEVEL(path, toplevel_expanded) -> string or nil:
  # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  # How: GIT_PATH_RELATIVE_TO_TOPLEVEL implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  (same as hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH)

# [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
# How: COMPOSITION with IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS — ORDER: union-set Git gate in hub then depth/extension/hidden/time/permission then callback; SHARED DATA: rel_git, staged_and_modified_set, git_toplevel; PRE: GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET when git_scope_n is :staged_and_modified ([PROC-IMPL_PSEUDOCODE_TOKENS]). [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_staged_and_modified_fragment:
  # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_staged_and_modified_fragment implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IS :staged_and_modified THEN (staged_and_modified_set, git_toplevel) := GIT_STAGED_AND_MODIFIED_RELATIVE_PATHS_SET(root) END IF
  FOR each file path FROM walk:
    # How: Per-file union-set membership ([REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]).
    IF staged_and_modified_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT staged_and_modified_set.contains(rel_git)
    END IF
    APPLY subsequent gates per hub ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS])
END PROCEDURE
