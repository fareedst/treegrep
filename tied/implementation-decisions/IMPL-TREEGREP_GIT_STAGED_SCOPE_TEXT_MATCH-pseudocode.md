# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
# Summary: GIT_STAGED_RELATIVE_PATHS_SET from diff --cached --name-only -z; RAISE NotAGitRepositoryError on git failure; gate before other traverse filters ([REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
# How: Contract supplement (S06.4 [PROC-AGENT_REQ_CHECKLIST]) — explicit INPUT/OUTPUT; GIT_REPOSITORY_TOPLEVEL and GIT_PATH_RELATIVE_TO_TOPLEVEL normative in hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH ([PROC-IMPL_CODE_TEST_SYNC]).
# CONTRACT:
#   GIT_STAGED_RELATIVE_PATHS_SET — INPUT: search_root_expanded (string). OUTPUT: (path_set Set of repo-relative strings, toplevel_path string).
#   TRAVERSE_FOR_SEARCH_staged_fragment — INPUT: git_scope_n, root, walk file paths, hub-loaded staged_set and git_toplevel. OUTPUT: filter so only rel_git in staged_set reach APPLY subsequent gates; walk stat/permission errors follow hub TRAVERSE_FOR_SEARCH and permission_behavior REQs ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL stub — GIT_REPOSITORY_TOPLEVEL in hub ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
FUNCTION GIT_REPOSITORY_TOPLEVEL(search_root_expanded) -> toplevel_path:
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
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

# How: diff --cached --name-only -z at repo toplevel; non-success → NotAGitRepositoryError; NUL-split to Set ([REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_STAGED_RELATIVE_PATHS_SET(search_root_expanded) -> (Set, toplevel_path):
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # How: GIT_STAGED_RELATIVE_PATHS_SET implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # How: invoke hub GIT_REPOSITORY_TOPLEVEL ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]) then this IMPL owns diff --cached subprocess ([IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]).
  top := GIT_REPOSITORY_TOPLEVEL(search_root_expanded)
  CALL git -C top diff --cached --name-only -z
  RAISE NotAGitRepositoryError ON git exit non-success
  RETURN (split NUL to Set omitting empties, top)

# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
# How: Cross-IMPL stub — GIT_PATH_RELATIVE_TO_TOPLEVEL normative in hub; inline duplicate removed S06.4 ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [PROC-IMPL_CODE_TEST_SYNC]). [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_PATH_RELATIVE_TO_TOPLEVEL(path, toplevel_expanded) -> string or nil:
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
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

# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
# How: COMPOSITION with IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS — ORDER in hub: Git staged_set gate then depth then extension gates then hidden/time/permission then match_callback; SHARED DATA: rel_git, staged_set, git_toplevel; PRE: hub loaded set when git_scope_n is :staged; POST: composed gates per hub ([PROC-IMPL_PSEUDOCODE_TOKENS]). [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_staged_fragment:
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_staged_fragment implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IS :staged THEN (staged_set, git_toplevel) := GIT_STAGED_RELATIVE_PATHS_SET(root) END IF
  FOR each file path FROM walk:
    # How: Per-file staged membership ([REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]).
    IF staged_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT staged_set.contains(rel_git)
    END IF
    APPLY subsequent gates per hub ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS])
END PROCEDURE
