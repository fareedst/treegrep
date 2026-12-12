# [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] Summary: Optional mtime lower bound in traversal: skip files with mtime strictly before coerced bound when after_time and time_field :modified; composes with upper, range, created, date-only, and permission IMPLs on one traverse path.
# [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] How: Contract — INPUT: after_time, time_field, each traversed file path; OUTPUT: callback sees only eligible files; DATA: coerced lower Time or nil; CONTROL: synchronous traversal before matchers.
# [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] How: S11 E2E boundary: none (no native GUI); mtime gates from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# function modified_time_lower_bound_time(after_time, time_field)
#   # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
#   # How: nil unless after_time set and time_field == :modified; else invoke coerce_time_bound(after_time, :lower) — cross-IMPL dependency [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND].
#
# function coerce_time_bound (delegates to DATE_ONLY IMPL)
#   # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
#   # How: Implementation and error mapping owned by DATE_ONLY IMPL; SearchRoot invokes that coercion only.
#
# function traverse_for_search file branch (mtime gates; composed_with UPPER, RANGE, CREATED, DATE_ONLY, PERMISSION)
#   # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
#   # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
#   # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
#   # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
#   # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
#   # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
#   # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
#   # How: Composition — shared DATA lower_bound, upper_bound; PRE: bounds coerced via DATE_ONLY; ORDER: invoke ensure_created_time_supported_if_needed! (cross-IMPL [IMPL-TREEGREP_CREATED_TIME_BOUNDS]) then invoke validate_modified_time_closed_range! (cross-IMPL [IMPL-TREEGREP_MODIFIED_TIME_RANGE]) then Find; FOR each file WHEN bounds active: t = file_time_for_search_bounds! (cross-IMPL [IMPL-TREEGREP_CREATED_TIME_BOUNDS]); ON Errno::EACCES or Errno::EPERM apply permission IMPL pair (soft skip vs re-raise per WARN/SILENT IMPLs); ON any other error from file_time_for_search_bounds! PROPAGATE (e.g. CreatedTimeUnavailableError from CREATED IMPL); POST: closed interval before yield.
#   # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
#   # How: Explicit branch steps (same code path documents both REQs) — IF lower_bound AND t < lower_bound THEN next; IF upper_bound AND t > upper_bound THEN next; ELSE yield path to callback.
