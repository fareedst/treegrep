# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
# Summary: GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET from git diff --name-only -z; RAISE NotAGitRepositoryError on failure ([REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]).
# S11 E2E boundary: none — git diff --name-only subprocess and SearchRun→SearchRoot wiring (validate_git_scope!, TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE) are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# How: Phase G — TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE (normative hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH PROCEDURE TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE): traverse_for_search calls SearchRun.validate_git_scope! before GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET when git_scope_n is :modified_unstaged; composition test records [[:modified_unstaged, nil, nil]] ([PROC-IMPL_CODE_TEST_SYNC] Phase G; [PROC-AGENT_REQ_CHECKLIST] S09.SYNC).

# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
# How: Contract supplement (S06.4 [PROC-AGENT_REQ_CHECKLIST]) — explicit INPUT/OUTPUT; GIT_REPOSITORY_TOPLEVEL and GIT_PATH_RELATIVE_TO_TOPLEVEL are normative only in hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH ([PROC-IMPL_CODE_TEST_SYNC]).
# CONTRACT:
#   GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET — INPUT: search_root_expanded (string). OUTPUT: (path_set Set of repo-relative strings, toplevel_path string).
#   TRAVERSE_FOR_SEARCH_modified_unstaged_fragment — INPUT: git_scope_n, root, walk file paths, hub-loaded modified_unstaged_set and git_toplevel. OUTPUT: filter so only rel_git in modified_unstaged_set reach APPLY subsequent gates; walk stat/permission errors follow hub TRAVERSE_FOR_SEARCH and permission_behavior REQs ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL stub — GIT_REPOSITORY_TOPLEVEL defined in hub ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
FUNCTION GIT_REPOSITORY_TOPLEVEL(search_root_expanded) -> toplevel_path:
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # How: GIT_REPOSITORY_TOPLEVEL implements git scope fragment per REQ.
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

# How: git diff --name-only -z (WT vs index); non-success → NotAGitRepositoryError ([REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET(search_root_expanded) -> (Set, toplevel_path):
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # How: GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # How: invoke hub GIT_REPOSITORY_TOPLEVEL ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]) then this IMPL owns diff --name-only subprocess ([IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]).
  top := GIT_REPOSITORY_TOPLEVEL(search_root_expanded)
  CALL git -C top diff --name-only -z
  RAISE NotAGitRepositoryError ON git exit non-success
  RETURN (split NUL to Set omitting empties, top)

# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL stub — GIT_PATH_RELATIVE_TO_TOPLEVEL normative in hub ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_PATH_RELATIVE_TO_TOPLEVEL(path, toplevel_expanded) -> string or nil:
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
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

# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
# How: COMPOSITION with IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS — ORDER in hub: after this fragment Git membership gate, depth/min_max then include_extensions/exclude_extensions (exclude wins) then hidden/time/permission then match_callback; SHARED DATA: rel_git, modified_unstaged_set, git_toplevel from hub load; PRE: hub selected :modified_unstaged and populated set via GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET; POST: only paths passing all composed gates invoke callback ([PROC-IMPL_PSEUDOCODE_TOKENS]). [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_modified_unstaged_fragment:
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_modified_unstaged_fragment implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IS :modified_unstaged THEN (modified_unstaged_set, git_toplevel) := GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET(root) END IF
  FOR each file path FROM walk:
    # How: Same token set as procedure header — per-file membership gate ([REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]).
    IF modified_unstaged_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT modified_unstaged_set.contains(rel_git)
    END IF
    APPLY subsequent gates per hub ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS])
END PROCEDURE
