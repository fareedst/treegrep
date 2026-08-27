# [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
# Multiple exclude basenames share one normalized set; prune if basename in set; uniq makes duplicate inputs harmless.
#
# function normalized_exclude_dir_basenames(exclude_dir_names)
#   # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
#   # Coerce to array, strip, reject empty, uniq, freeze — every unique name will be checked at each directory.
#   return array_strip_reject_empty_uniq_freeze(exclude_dir_names)
#
# function traverse_for_search(effective_root, exclude_dir_names, match_callback)
#   # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
#   # Same as single-name case: excluded = normalized set; for each directory, prune if basename in excluded.
#   excluded = normalized_exclude_dir_basenames(exclude_dir_names)
#   Find.find(effective_root) do |path|
#     if directory?(path) && excluded.include?(basename(path))
#       Find.prune
#     elsif file?(path)
#       match_callback(path)
#     end
#   end
