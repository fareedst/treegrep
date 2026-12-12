# [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
# Summary: Compile exclude regex sources before Find; prune directory when canonical rel matches any regexp via match?.
# S11 E2E boundary: none — no native GUI, window server, or OS dialog; traverse and validated-traverse paths are exercised in search_root_exclude_dir_test.rb; Phase G pipeline with exclude_dir_relative_path_regexes in session_summary_pipeline_composition_test.rb; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# function compiled_exclude_dir_relative_path_regexes!(pattern_strings)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
#   # nil -> []; else array strip reject empty uniq; each Regexp.new rescue RegexpError -> InvalidExcludeDirRegexError.
#   return frozen_array_of_regex_or_raise(pattern_strings)
#
# function traverse_for_search(..., exclude_dir_relative_path_regexes, ...)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
#   # excluded_rel_res = compiled list; on directory rel, prune if any excluded_rel_res.match?(rel).
#   excluded_rel_res = compiled_exclude_dir_relative_path_regexes!(exclude_dir_relative_path_regexes)
#   ...
