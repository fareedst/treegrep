# [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS] Summary: When time_field :created and bounds set, probe birthtime support, use birthtime per file for bound checks, map unsupported FS errors to CreatedTimeUnavailableError; integrates with range validation and same traverse comparisons as mtime.
# [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS] How: Contract — INPUT: expanded_search_root, time_field, after_time, before_time, each file path; OUTPUT: birthtime-based eligibility when applicable; DATA: probe path. CONTROL: probe after bounds computed, before range validation and Find.
# [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS] How: S11 E2E boundary: none (no native GUI, window server, or OS dialog); birthtime probe, :created traverse gates, and TRAVERSE_FOR_SEARCH_ENSURE_CREATED binding are library Ruby invocable from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# function ensure_created_time_supported_if_needed!(root, time_field, after_time, before_time)
#   # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
#   # How: no-op unless time_field == :created and a bound present; else write temp probe under root, invoke read_birthtime_for_bounds!(probe). ON probe File.write failure PROPAGATE. After successful read: unlink probe; ON that unlink failure PROPAGATE (raw I/O, not CreatedTimeUnavailableError). After any exception from write/read: unlink probe best-effort (swallow SystemCallError on cleanup) then re-raise primary so semantic errors (e.g. CreatedTimeUnavailableError) are not masked. Ordering: runs before closed-range validation in traverse_for_search (full RANGE/LOWER/UPPER composition in traverse integration block below).
#
# function read_birthtime_for_bounds!(path)
#   # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
#   # How: File.birthtime(path); ON NotImplementedError/ENOTSUP/EOPNOTSUPP raise CreatedTimeUnavailableError — shared by probe and per-file :created bounds.
#
# function file_time_for_search_bounds!(path, time_field)
#   # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
#   # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
#   # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
#   # How: :created → invoke read_birthtime_for_bounds!(path); :modified and other time_field → File.mtime(path); mtime errors PROPAGATE — do not map mtime failures to CreatedTimeUnavailableError (traverse applies permission-only rescue per [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] permission cross-refs).
#
# function traverse_for_search integration
#   # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
#   # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
#   # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
#   # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
#   # How: Cross-IMPL composition — uses lower/upper helpers from modified or created IMPLs already computed; ORDER: TRAVERSE_FOR_SEARCH_ENSURE_CREATED (invoke ensure_created_time_supported_if_needed! with expanded root + caller time kwargs) then validate_modified_time_closed_range then walk; per-file t feeds same lower/upper IF branches as LOWER traverse (shared code path; collision: one t per path for both compares). composed_with [IMPL-TREEGREP_MODIFIED_TIME_RANGE] PRE after probe; shared DATA lower_bound, upper_bound, t with [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND]. Phase G composition test: search_run_search_root_composition_test.rb ([PROC-IMPL_CODE_TEST_SYNC]).
