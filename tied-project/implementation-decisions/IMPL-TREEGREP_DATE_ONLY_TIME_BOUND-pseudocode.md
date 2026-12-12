# [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND] Summary: Coerce bound values to Time (exact Time, local calendar day for Date/String, or #to_time); invalid or empty strings raise InvalidTimeBoundError; disallowed types raise ArgumentError.
# [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND] How: Contract — INPUT: value (Time | Date | String | object responding to #to_time), bound_kind (:lower | :upper). OUTPUT: Time instant. DATA: local calendar boundaries for date-only values. CONTROL: synchronous; zone-offset string parsing out of REQ scope. Cross-IMPL callers: [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] created-bound helpers — each supplies coerced instants to RANGE and traverse gates.
#
# function coerce_time_bound(value, bound_kind)
#   # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
#   # How: IF Time RETURN value; IF Date RETURN day start or end per bound_kind; IF String delegate coerce_string_time_bound!; IF value responds to #to_time invoke value.to_time and RETURN (exceptions PROPAGATE); ELSE ArgumentError.
#
# function coerce_string_time_bound!(str, bound_kind)
#   # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
#   # How: strip to_s; empty → InvalidTimeBoundError; Date.parse then coerce_time_bound(Date); rescue parse errors → InvalidTimeBoundError; re-raise InvalidTimeBoundError.
#
# function date_to_local_day_start(date)
#   # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
#   # How: Time.local midnight at (y,m,d).
#
# function date_to_local_day_end(date)
#   # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
#   # How: latest subsecond on local calendar date (23:59:59.999999999).
