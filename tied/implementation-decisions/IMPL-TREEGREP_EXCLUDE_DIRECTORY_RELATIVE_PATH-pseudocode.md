# [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
# Summary: Normalize relative exclude strings and prune when visited directory's canonical relative path from search root is in the set.
# S11 E2E boundary: none — no native GUI, window server, or OS dialog; exact relative-path exclude exercised in search_root_exclude_dir_test.rb; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# function normalized_exclude_dir_relative_paths(list)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
#   # Array, strip, backslash->slash, drop absolute Pathnames, cleanpath, canonical_relative_path_string, uniq, freeze.
#   return normalized_frozen_set(list)
#
# function directory_relative_to_search_root(dir_abs, expanded_root)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
#   # Pathname relative_path_from root then canonical_relative_path_string; rescue ArgumentError -> nil.
#   return canonical_rel_or_nil(dir_abs, expanded_root)
#
# function traverse_for_search(effective_root, exclude_dir_names, exclude_dir_relative_paths, match_callback)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
#   # After basename prune check, if directory_relative_to_search_root in excluded_rel set then Find.prune.
#   root = expand_path(effective_root)
#   excluded_rel = normalized_exclude_dir_relative_paths(exclude_dir_relative_paths)
#   Find.find(effective_root) do |path|
#     if directory?(path)
#       prune if basename_rule(path)
#       rel = directory_relative_to_search_root(path, root)
#       prune if rel && excluded_rel.include?(rel)
#     elsif file?(path)
#       match_callback(path)
#     end
#   end
