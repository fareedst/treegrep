# [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
# Normalize exclude list and prune excluded directory basenames during Find traversal so no file under them is matched.
#
# function normalized_exclude_dir_basenames(exclude_dir_names)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
#   # Coerce to array, strip strings, drop empty, uniq, freeze; nil -> empty frozen array.
#   return frozen_empty_array_if_nil_else_normalized_set(exclude_dir_names)
#
# function traverse_for_search(effective_root, exclude_dir_names, match_callback)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
#   # Walk tree with Find; on directory if basename in exclude set call Find.prune; on file invoke match_callback.
#   excludes = normalized_exclude_dir_basenames(exclude_dir_names)
#   Find.find(effective_root) do |path|
#     if directory?(path) && basename(path) in excludes
#       Find.prune
#     elsif file?(path)
#       match_callback(path)
#     end
#   end
#
# function traverse_for_search_after_validating_queries(..., exclude_dir_names, match_callback)
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
#   # Same as traverse_for_search after filename/content query validation passes.
#   validate_queries(...)
#   traverse_for_search(effective_root, exclude_dir_names, match_callback)
