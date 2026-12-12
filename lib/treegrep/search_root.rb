# frozen_string_literal: true

require "date"
require "find"
require "open3"
require "pathname"
require "set"
require_relative "search_run"
require_relative "search_match"
require_relative "directory_basename_text_match"

module Treegrep
  module SearchRoot
    TIME_BOUND_PARSE_ERRORS = [ArgumentError].tap { |a| a << Date::Error if defined?(Date::Error) }.freeze

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # How: Single Open3 env for every git child process in this module so Git never blocks on a credential TTY ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] and sibling git_scope REQs).
    GIT_OPEN3_ENV = { "GIT_TERMINAL_PROMPT" => "0" }.freeze

    class InvalidSearchRootError < StandardError; end

    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
    # How: Typed failure when an exclude-directory pattern string does not compile ([REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] invalid-regex boundary).
    class InvalidExcludeDirRegexError < StandardError; end

    # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
    # How: Typed failure when after_time and before_time are both active for :modified but the lower bound is after the upper bound ([REQ-TREEGREP_MODIFIED_TIME_RANGE]).
    class InvalidModifiedTimeRangeError < StandardError; end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # How: Typed failure when time_field is :created but birth time cannot be read for the search root file system ([REQ-TREEGREP_CREATED_TIME_BOUNDS]).
    class CreatedTimeUnavailableError < StandardError; end

    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: Typed failure when a time-bound string cannot be parsed ([REQ-TREEGREP_DATE_ONLY_TIME_BOUND] invalid date string boundary).
    class InvalidTimeBoundError < StandardError; end

    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # How: Typed failure when min_depth is negative or not an Integer ([REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]).
    class InvalidMinDepthError < StandardError; end

    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # How: Typed failure when max_depth is negative or not an Integer ([REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]).
    class InvalidMaxDepthError < StandardError; end

    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # How: Typed failure when both min_depth and max_depth are set but min_depth > max_depth ([REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH] invalid-range; [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH] composition).
    class InvalidSearchDepthRangeError < StandardError; end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: Raised when git_scope uses Git but the search root is not inside a Git working tree ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
    class NotAGitRepositoryError < StandardError; end

    module_function

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
    # [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
    # How: Depth-first like Find.find (yield before recurse, Find.prune supported); recurses into symlink dirs only when follow_symlinks or path is search_root_expanded ([REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]). When following symlinks, (dev, ino) ancestor stack skips recursion on cycles — terminates, no duplicate subtree walks ([REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]).
    def search_find_each(top, follow_symlinks:, search_root_expanded:, ignore_error: true)
      fs_encoding = Encoding.find("filesystem")
      path = top.to_s.dup
      raise Errno::ENOENT, path unless File.exist?(path)

      path = path.to_path if path.respond_to?(:to_path)
      enc = path.encoding == Encoding::US_ASCII ? fs_encoding : path.encoding
      inode_stack = []
      walk = lambda do |file|
        catch(:prune) do
          yield file.dup
          next unless File.directory?(file)

          recurse = !File.symlink?(file) || follow_symlinks || File.expand_path(file) == search_root_expanded
          next unless recurse

          begin
            st = File.stat(file)
          rescue Errno::ENOENT, Errno::EACCES, Errno::ENOTDIR, Errno::ELOOP, Errno::ENAMETOOLONG
            raise unless ignore_error

            next
          end
          pair = [st.dev, st.ino]
          # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
          # How: Symlink cycles — same directory inode in ancestry ⇒ do not list children again ([REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]).
          next if inode_stack.include?(pair)

          inode_stack.push(pair)
          begin
            # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
            # How: LIST_DIRECTORY_ERRORS — directory_child_names_or_nil rescues only Dir.children; recursive walk.call stays here so TRAVERSE_FILE_TIME_GATE strict re-raise propagates ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]).
            fs = directory_child_names_or_nil(file, enc, ignore_error)
            if fs
              fs.sort!
              fs.each do |name|
                walk.call(File.join(file, name))
              end
            end
          ensure
            inode_stack.pop
          end
        end
      end
      walk.call(path)
      nil
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
    # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
    # How: FUNCTION EFFECTIVE_SEARCH_ROOT — validate_process_cwd! (CONTRACT INPUT); then empty user_root_path → default_branch_effective_root(process_cwd); else RESOLVE_EXPLICIT_SEARCH_ROOT.
    def effective_search_root(user_root_path, process_cwd)
      validate_process_cwd!(process_cwd)
      if empty_user_root?(user_root_path)
        default_branch_effective_root(process_cwd)
      else
        resolve_explicit_search_root(user_root_path, process_cwd)
      end
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: PROCEDURE ATTACH_SUMMARY_SEARCH_ROOT — SET run_summary.effective_search_root TO DISPLAY_PATH(effective_root).
    def attach_summary_search_root(run_summary, effective_root)
      run_summary["effective_search_root"] = display_path(effective_root)
    end

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
    # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
    # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
    # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
    # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
    # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
    # [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
    # How: PROCEDURE TRAVERSE_FOR_SEARCH — search_find_each under effective_root; files only to callback (optional min_depth, max_depth, include_extensions then exclude_extensions — exclude wins when both lists match [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS], hidden-path exclusion per [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] unless include_hidden true [REQ-TREEGREP_INCLUDE_HIDDEN_FILES], time bounds, closed-range validation); follow_symlinks false (default) per [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]; follow_symlinks true with inode ancestry per [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]; directory dot-segment → Find.prune when not include_hidden; exclude_dir_names / relative paths / regexes → Find.prune; invalid regex → InvalidExcludeDirRegexError; time-range and depth validation as documented in other REQs. permission_behavior :warn_and_continue / :silent_skip — unreadable time metadata skips file; path recorded only for :warn_and_continue ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]). git_scope :tracked — git ls-files; :untracked — git ls-files --others --exclude-standard; :staged — git diff --cached --name-only; :modified_unstaged — git diff --name-only (working tree vs index; untracked files not listed); :staged_and_modified — union of staged and modified-unstaged path sets (each path at most once); :specific_commit — paths from diff-tree --name-status for commit_ref (rev-parse verify); :commit_range — paths from git log --name-status for commit_range; include_deleted (default false) includes git D / rename-source paths in those sets ([REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]); when include_deleted true, after the walk, eligible paths missing from the worktree are yielded so path-based matching can see them ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]); MissingGitCommitRefError / InvalidGitCommitRefError / MissingGitCommitRangeError / InvalidGitCommitRangeError from SearchRun when applicable; NotAGitRepositoryError if root not in a repo ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]).
    def traverse_for_search(effective_root, exclude_dir_names: nil, exclude_dir_relative_paths: nil,
                            exclude_dir_relative_path_regexes: nil, after_time: nil, before_time: nil, time_field: nil,
                            min_depth: nil, max_depth: nil, include_extensions: nil, exclude_extensions: nil,
                            include_hidden: false, follow_symlinks: false, permission_behavior: :fail_fast,
                            unreadable_skipped: nil, git_scope: nil, commit_ref: nil, commit_range: nil,
                            include_deleted: nil, include_renamed: nil, directory_basename_query: nil,
                            &match_callback)
      # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
      # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
      # How: Phase G composition — TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE: validate_permission_behavior! then
      #      TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE (SearchRun.validate_git_scope! with git_scope, commit_ref, commit_range; normalized scope includes :modified_unstaged per [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]) before Find-backed walk ([PROC-IMPL_CODE_TEST_SYNC] Phase G).
      perm = Treegrep::SearchRun.validate_permission_behavior!(permission_behavior)
      git_scope_n = Treegrep::SearchRun.validate_git_scope!(git_scope, commit_ref: commit_ref,
                                                                           commit_range: commit_range)
      include_deleted_flag = if git_scope_n == :specific_commit || git_scope_n == :commit_range
                                 Treegrep::SearchRun.validate_include_deleted!(include_deleted)
                               else
                                 false
                               end
      include_renamed_flag = if git_scope_n == :specific_commit || git_scope_n == :commit_range
                                 Treegrep::SearchRun.validate_include_renamed!(include_renamed)
                               else
                                 false
                               end
      excluded = normalized_exclude_dir_basenames(exclude_dir_names)
      excluded_rel = normalized_exclude_dir_relative_paths(exclude_dir_relative_paths)
      excluded_rel_res = compiled_exclude_dir_relative_path_regexes!(exclude_dir_relative_path_regexes)
      lower_bound = modified_time_lower_bound_time(after_time, time_field) ||
                    created_time_lower_bound_time(after_time, time_field)
      upper_bound = modified_time_upper_bound_time(before_time, time_field) ||
                    created_time_upper_bound_time(before_time, time_field)
      root = File.expand_path(effective_root.to_s)
      dir_q = directory_basename_query.to_s
      dir_q_active = Treegrep::SearchRun.directory_query_active?(dir_q)
      min_depth_gate = normalized_min_depth!(min_depth)
      max_depth_gate = normalized_max_depth!(max_depth)
      validate_search_depth_range!(min_depth_gate, max_depth_gate)
      include_ext_suffixes = normalized_include_extension_suffixes(include_extensions)
      exclude_ext_suffixes = normalized_exclude_extension_suffixes(exclude_extensions)
      # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
      # How: Phase G composition — TRAVERSE_FOR_SEARCH_ENSURE_CREATED: CALL ensure_created_time_supported_if_needed!
      #      with expanded root and caller after_time/before_time/time_field after bound normalization, before
      #      closed-range validate and Find ([PROC-IMPL_CODE_TEST_SYNC]).
      ensure_created_time_supported_if_needed!(root, time_field, after_time, before_time)
      validate_modified_time_closed_range!(lower_bound, upper_bound)
      tracked_set = nil
      untracked_set = nil
      staged_set = nil
      modified_unstaged_set = nil
      staged_and_modified_set = nil
      specific_commit_set = nil
      commit_range_set = nil
      git_toplevel = nil
      if git_scope_n == :tracked
        tracked_set, git_toplevel = git_tracked_relative_paths_set!(root)
      elsif git_scope_n == :untracked
        untracked_set, git_toplevel = git_untracked_relative_paths_set!(root)
      elsif git_scope_n == :staged
        staged_set, git_toplevel = git_staged_relative_paths_set!(root)
      elsif git_scope_n == :modified_unstaged
        modified_unstaged_set, git_toplevel = git_modified_unstaged_relative_paths_set!(root)
      elsif git_scope_n == :staged_and_modified
        staged_and_modified_set, git_toplevel = git_staged_and_modified_relative_paths_set!(root)
      elsif git_scope_n == :specific_commit
        specific_commit_set, git_toplevel = git_specific_commit_relative_paths_set!(
          root, commit_ref.to_s.strip, include_deleted: include_deleted_flag, include_renamed: include_renamed_flag
        )
      elsif git_scope_n == :commit_range
        commit_range_set, git_toplevel = git_commit_range_relative_paths_set!(
          root, commit_range.to_s.strip, include_deleted: include_deleted_flag, include_renamed: include_renamed_flag
        )
      end
      # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
      # [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
      # How: Depth-first walk compatible with Find.prune; search_find_each recurses symlink dirs when follow_symlinks or at search root ([REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]); inode ancestry prevents non-terminating symlink cycles ([REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]).
      search_find_each(effective_root.to_s, follow_symlinks: follow_symlinks, search_root_expanded: root) do |path|
        if File.directory?(path)
          pruned = directory_traversal_pruned?(path, root, include_hidden, excluded, excluded_rel, excluded_rel_res)
          Find.prune if pruned
          # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
          if dir_q_active && !pruned && Treegrep::DirectoryBasenameTextMatch.keep_path?(path, dir_q)
            match_callback.call(path)
          end
        elsif File.file?(path)
          next if dir_q_active
          # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
          # How: Symlink files are not match candidates when follow_symlinks is false ([REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]).
          next if !follow_symlinks && File.symlink?(path)

          if tracked_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !tracked_set.include?(rel_git)
          elsif untracked_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !untracked_set.include?(rel_git)
          elsif staged_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !staged_set.include?(rel_git)
          elsif modified_unstaged_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !modified_unstaged_set.include?(rel_git)
          elsif staged_and_modified_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !staged_and_modified_set.include?(rel_git)
          elsif specific_commit_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !specific_commit_set.include?(rel_git)
          elsif commit_range_set
            rel_git = git_path_relative_to_toplevel(path, git_toplevel)
            next if rel_git.nil? || !commit_range_set.include?(rel_git)
          end

          if min_depth_gate || max_depth_gate
            depth = file_depth_from_search_root(path, root)
            next if min_depth_gate && depth < min_depth_gate
            next if max_depth_gate && depth > max_depth_gate
          end
          if include_ext_suffixes || exclude_ext_suffixes
            bn = File.basename(path)
            if include_ext_suffixes
              next unless include_ext_suffixes.any? { |sfx| bn.end_with?(sfx) }
            end
            if exclude_ext_suffixes
              next if exclude_ext_suffixes.any? { |sfx| bn.end_with?(sfx) }
            end
          end
          unless include_hidden
            file_rel = canonical_relative_file_path_from_search_root(path, root)
            next if file_rel && relative_path_has_hidden_segment?(file_rel)
          end
          # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
          # How: TRAVERSE_FILE_TIME_GATE / TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP — file_time_for_search_bounds! then lower/upper compares; on EACCES/EPERM soft modes skip file; APPEND unreadable_skipped only when perm == :warn_and_continue; else RAISE ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
          if lower_bound || upper_bound
            t = begin
              file_time_for_search_bounds!(path, time_field)
            rescue Errno::EACCES, Errno::EPERM
              if Treegrep::SearchRun.read_permission_failure_soft?(perm)
                unreadable_skipped << path if unreadable_skipped && perm == :warn_and_continue
                next
              end
              raise
            end
            next if lower_bound && t < lower_bound
            next if upper_bound && t > upper_bound
          end

          match_callback.call(path)
        end
      end

      commit_paths_set = specific_commit_set || commit_range_set
      emit_missing = !dir_q_active && (include_deleted_flag || include_renamed_flag)
      # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
      # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
      # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
      # How: Phase G composition — TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS: pass normalized lower_bound/upper_bound into EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE (same values as main-walk time gate; [PROC-IMPL_CODE_TEST_SYNC] Phase G).
      each_commit_scope_path_missing_from_worktree(
        commit_paths_set, git_toplevel, root, emit_missing, follow_symlinks,
        min_depth_gate, max_depth_gate, include_ext_suffixes, exclude_ext_suffixes,
        include_hidden, lower_bound, upper_bound, &match_callback
      )
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
    # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
    # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
    # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
    # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
    # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # How: VALIDATED_TRAVERSE_THIN_WRAPPER — COMPOSITION thin entry: validate_search_run_queries! (optional filename_match_options / content_match_options for invert_match) then TRAVERSE_FOR_SEARCH with the same traverse keyword map (exclude_dir_*, after_time, before_time, time_field, min_depth, max_depth, include_extensions, exclude_extensions, include_hidden, follow_symlinks, permission_behavior, unreadable_skipped, git_*); include_hidden true per [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]; follow_symlinks per [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]; permission_behavior / unreadable_skipped per [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]; git_scope, commit_ref, commit_range, include_deleted per [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] ([PROC-IMPL_CODE_TEST_SYNC] Phase G).
    def traverse_for_search_after_validating_queries(effective_root, filename_query, content_query, exclude_dir_names: nil,
                                                      exclude_dir_relative_paths: nil, exclude_dir_relative_path_regexes: nil,
                                                      after_time: nil, before_time: nil, time_field: nil, min_depth: nil,
                                                      max_depth: nil, include_extensions: nil, exclude_extensions: nil,
                                                      include_hidden: false, follow_symlinks: false, filename_match_options: {},
                                                      content_match_options: {}, permission_behavior: :fail_fast,
                                                      unreadable_skipped: nil, git_scope: nil, commit_ref: nil,
                                                      commit_range: nil, include_deleted: nil, include_renamed: nil,
                                                      &match_callback)
      Treegrep::SearchRun.validate_search_run_queries!(filename_query, content_query,
                                                      filename_match_options: filename_match_options,
                                                      content_match_options: content_match_options)
      traverse_for_search(effective_root, exclude_dir_names: exclude_dir_names,
                                         exclude_dir_relative_paths: exclude_dir_relative_paths,
                                         exclude_dir_relative_path_regexes: exclude_dir_relative_path_regexes,
                                         after_time: after_time, before_time: before_time, time_field: time_field,
                                         min_depth: min_depth, max_depth: max_depth,
                                         include_extensions: include_extensions,
                                         exclude_extensions: exclude_extensions,
                                         include_hidden: include_hidden, follow_symlinks: follow_symlinks,
                                         permission_behavior: permission_behavior,
                                         unreadable_skipped: unreadable_skipped,
                                         git_scope: git_scope,
                                         commit_ref: commit_ref,
                                         commit_range: commit_range,
                                         include_deleted: include_deleted,
                                         include_renamed: include_renamed,
                                         &match_callback)
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: VALIDATE_MAX_RESULTS then VALIDATE_SEARCH_RUN_QUERIES; match_transport_for_each_matching_path (git/history/snapshot + permission + unreadable_skipped); TRAVERSE_FOR_SEARCH; yield paths where PATH_MATCHES_SEARCH_RUN; break when match count reaches max_results ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]). :warn_and_continue uses unreadable_skipped Array for skipped paths ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]); :silent_skip does not populate it ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]). git_scope :tracked / :untracked / :staged / :modified_unstaged / :staged_and_modified / :specific_commit (with commit_ref) / :commit_range (with commit_range); include_deleted / include_renamed / history_content_source for commit-based scopes per [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH].
    # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — downstream callers merge SearchRun.build_session_summary_content using identical query strings and forwarded kwargs after collecting yields ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]); Phase G session_summary_pipeline_composition_test.rb covers bindings including git_scope + history_content_source forwarding ([PROC-IMPL_CODE_TEST_SYNC]).
    def each_matching_path_after_validating_queries(effective_root, filename_query, content_query,
                                                    exclude_dir_names: nil, exclude_dir_relative_paths: nil,
                                                    exclude_dir_relative_path_regexes: nil, after_time: nil,
                                                    before_time: nil, time_field: nil, min_depth: nil, max_depth: nil,
                                                    include_extensions: nil, exclude_extensions: nil,
                                                    include_hidden: false, follow_symlinks: false,
                                                    filename_match_options: {},
                                                    content_match_options: {}, match_logic: :and, max_results: nil,
                                                    permission_behavior: :fail_fast, unreadable_skipped: nil,
                                                    git_scope: nil, commit_ref: nil, commit_range: nil,
                                                    include_deleted: nil, include_renamed: nil,
                                                    history_content_source: nil)
      raise ArgumentError, "each_matching_path_after_validating_queries requires a block" unless block_given?

      Treegrep::SearchRun.validate_max_results!(max_results)
      Treegrep::SearchRun.validate_search_run_queries!(filename_query, content_query,
                                                       filename_match_options: filename_match_options,
                                                       content_match_options: content_match_options)
      # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
      # How: Phase G — EACH_MATCHING_PATH_WITH_PERMISSION: match_transport_for_each_matching_path(git + permission kwargs) → perm, skipped; same values passed to traverse_for_search and path_matches_search_run? ([PROC-IMPL_CODE_TEST_SYNC]).
      # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
      # How: Phase G — EACH_MATCHING_BINDING_HISTORY_TRANSPORT: match_transport_for_each_matching_path(history_content_source, git_scope, commit_ref, commit_range, ...) → history_content_for_match, snapshot_ref; path_matches_search_run? receives those as history_content_source and commit_snapshot_ref ([PROC-IMPL_CODE_TEST_SYNC]).
      history_content_for_match, snapshot_ref, perm, skipped =
        Treegrep::SearchRun.match_transport_for_each_matching_path(
          git_scope: git_scope, commit_ref: commit_ref, commit_range: commit_range,
          history_content_source: history_content_source,
          permission_behavior: permission_behavior,
          unreadable_skipped: unreadable_skipped
        )
      n = 0
      traverse_for_search(effective_root, exclude_dir_names: exclude_dir_names,
                                         exclude_dir_relative_paths: exclude_dir_relative_paths,
                                         exclude_dir_relative_path_regexes: exclude_dir_relative_path_regexes,
                                         after_time: after_time, before_time: before_time, time_field: time_field,
                                         min_depth: min_depth, max_depth: max_depth,
                                         include_extensions: include_extensions,
                                         exclude_extensions: exclude_extensions,
                                         include_hidden: include_hidden, follow_symlinks: follow_symlinks,
                                         permission_behavior: perm,
                                         unreadable_skipped: skipped,
                                         git_scope: git_scope,
                                         commit_ref: commit_ref,
                                         commit_range: commit_range,
                                         include_deleted: include_deleted,
                                         include_renamed: include_renamed) do |path|
        next unless Treegrep::SearchMatch.path_matches_search_run?(
          path, filename_query, content_query,
          match_logic: match_logic,
          filename_match_options: filename_match_options,
          content_match_options: content_match_options,
          permission_behavior: perm,
          unreadable_skipped: skipped,
          history_content_source: history_content_for_match,
          commit_snapshot_ref: snapshot_ref,
          content_git_anchor_root: effective_root
        )

        yield path
        n += 1
        break if max_results && n >= max_results
      end
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
    # [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
    # How: Same traversal and caps as EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES but returns Integer count only ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]); max_results still stops counting early ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]).
    # How: Phase G [PROC-IMPL_CODE_TEST_SYNC] — COUNT_MATCHING_TO_EACH_MATCHING_KWARGS_FORWARD: **kwargs forwarded unchanged to each_matching_path_after_validating_queries (search_run_search_root_composition_test.rb).
    def count_matching_paths_after_validating_queries(effective_root, filename_query, content_query, **kwargs)
      n = 0
      each_matching_path_after_validating_queries(
        effective_root, filename_query, content_query, **kwargs
      ) { n += 1 }
      n
    end

    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    # [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
    # How: Dir-only enumeration — validate directory query composition, traverse with directory_basename_query, yield matching directory paths; max_results cap ([REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]).
    def each_matching_directory_path_after_validating_queries(effective_root, directory_query,
                                                               exclude_dir_names: nil, exclude_dir_relative_paths: nil,
                                                               exclude_dir_relative_path_regexes: nil, after_time: nil,
                                                               before_time: nil, time_field: nil, min_depth: nil,
                                                               max_depth: nil, include_extensions: nil,
                                                               exclude_extensions: nil, include_hidden: false,
                                                               follow_symlinks: false, max_results: nil,
                                                               permission_behavior: :fail_fast,
                                                               unreadable_skipped: nil, git_scope: nil,
                                                               commit_ref: nil, commit_range: nil,
                                                               include_deleted: nil, include_renamed: nil, **)
      raise ArgumentError, "each_matching_directory_path_after_validating_queries requires a block" unless block_given?

      Treegrep::SearchRun.validate_directory_only_search_run_queries!(directory_query, "", "")
      Treegrep::SearchRun.validate_max_results!(max_results)
      perm = Treegrep::SearchRun.validate_permission_behavior!(permission_behavior)
      n = 0
      traverse_for_search(
        effective_root,
        exclude_dir_names: exclude_dir_names,
        exclude_dir_relative_paths: exclude_dir_relative_paths,
        exclude_dir_relative_path_regexes: exclude_dir_relative_path_regexes,
        after_time: after_time, before_time: before_time, time_field: time_field,
        min_depth: min_depth, max_depth: max_depth,
        include_extensions: include_extensions,
        exclude_extensions: exclude_extensions,
        include_hidden: include_hidden, follow_symlinks: follow_symlinks,
        permission_behavior: perm,
        unreadable_skipped: unreadable_skipped,
        git_scope: git_scope,
        commit_ref: commit_ref,
        commit_range: commit_range,
        include_deleted: include_deleted,
        include_renamed: include_renamed,
        directory_basename_query: directory_query
      ) do |path|
        yield path
        n += 1
        break if max_results && n >= max_results
      end
    end

    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    def count_matching_directories_after_validating_queries(effective_root, directory_query, **kwargs)
      n = 0
      each_matching_directory_path_after_validating_queries(effective_root, directory_query, **kwargs) { n += 1 }
      n
    end

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
    # How: LIST_DIRECTORY_ERRORS — Dir.children only; on ENOENT/EACCES/ENOTDIR/ELOOP/ENAMETOOLONG either re-raise or return nil when ignore_error (search_find_each listing path). Callback exceptions from walk are not rescued here ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]).
    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    # How: Same prune predicates as directory branch in traverse_for_search before Find.prune ([REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]).
    def directory_traversal_pruned?(path, root, include_hidden, excluded, excluded_rel, excluded_rel_res)
      rel = directory_relative_to_search_root(path, root)
      return true if !include_hidden && rel && relative_path_has_hidden_segment?(rel)
      return true if excluded.include?(File.basename(path))
      return true if rel && excluded_rel.include?(rel)
      return true if rel && excluded_rel_res.any? { |re| re.match?(rel) }

      false
    end

    def directory_child_names_or_nil(dir_path, encoding, ignore_error)
      Dir.children(dir_path, encoding: encoding)
    rescue Errno::ENOENT, Errno::EACCES, Errno::ENOTDIR, Errno::ELOOP, Errno::ENAMETOOLONG
      raise unless ignore_error

      nil
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA CANONICAL_DIRECTORY_PATH(process_cwd) — File.realpath for existing directory (essence_pseudocode).
    def canonical_directory_path(path_string)
      File.realpath(path_string)
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA DISPLAY_PATH — stable summary string for absolute directory path.
    def display_path(absolute_directory_path)
      absolute_directory_path.to_s
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: TRIM_TO_EMPTY / empty_user_root? — absent, empty, or whitespace-only uses default-root branch (not explicit path).
    def empty_user_root?(user_root_path)
      user_root_path.nil? || user_root_path.to_s.strip.empty?
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: PROCEDURE validate_process_cwd! — CONTRACT EFFECTIVE_SEARCH_ROOT INPUT (process_cwd absolute directory); nil → InvalidSearchRootError;
    # existing path that is not a directory (e.g. plain file) → InvalidSearchRootError before default_branch_effective_root / RESOLVE_EXPLICIT_SEARCH_ROOT.
    # Missing process_cwd path is not checked here — default-branch ENOENT and explicit expand still apply.
    def validate_process_cwd!(process_cwd)
      raise InvalidSearchRootError, "process_cwd must be an absolute directory path (was nil)" if process_cwd.nil?

      path = process_cwd.to_s
      return unless existing_non_directory_path?(path)

      raise InvalidSearchRootError,
            "process_cwd must be an absolute directory path (not a directory: #{process_cwd})"
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA EXISTS && !IS_DIRECTORY — used only by validate_process_cwd! (essence_pseudocode PROCEDURE branch).
    def existing_non_directory_path?(path_string)
      File.exist?(path_string) && !File.directory?(path_string)
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
    # How: FUNCTION EFFECTIVE_SEARCH_ROOT THEN-branch — CANONICAL_DIRECTORY_PATH(process_cwd); Errno::ENOENT → InvalidSearchRootError (message pattern shared with missing explicit root slice).
    def default_branch_effective_root(process_cwd)
      canonical_directory_path(process_cwd)
    rescue Errno::ENOENT
      raise InvalidSearchRootError, "Search root does not exist: #{process_cwd}"
    end

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
    # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
    # How: FUNCTION RESOLVE_EXPLICIT_SEARCH_ROOT — expand_path then CANONICAL_DIRECTORY_PATH; ENOENT → missing-path error;
    # resolved non-directory (e.g. file; symlinks followed per platform) → directory-required error.
    def resolve_explicit_search_root(user_root_path, process_cwd)
      joined = File.expand_path(user_root_path.to_s, process_cwd.to_s)
      canonical = canonical_directory_path(joined)
      unless File.directory?(canonical)
        raise InvalidSearchRootError, "Search root must be a directory: #{user_root_path}"
      end
      canonical
    rescue Errno::ENOENT
      raise InvalidSearchRootError, "Search root does not exist: #{user_root_path}"
    end

    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
    # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
    # How: Normalize exclude list — Array, strip, drop empty, uniq (all basenames applied; duplicate list entries ignored); nil → empty frozen list (no pruning).
    def normalized_exclude_dir_basenames(exclude_dir_names)
      return [].freeze if exclude_dir_names.nil?

      Array(exclude_dir_names).map { |s| s.to_s.strip }.reject(&:empty?).uniq.freeze
    end

    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
    # How: Normalize relative exclude paths — strip, Pathname.cleanpath, forward-slash canonical form, drop empty, absolute entries dropped (out of scope), uniq; nil → empty frozen list.
    def normalized_exclude_dir_relative_paths(exclude_dir_relative_paths)
      return [].freeze if exclude_dir_relative_paths.nil?

      Array(exclude_dir_relative_paths).filter_map do |s|
        raw = s.to_s.strip.tr("\\", "/")
        p = Pathname.new(raw)
        next if p.to_s.empty? || p.absolute?

        canonical_relative_path_string(p.cleanpath)
      end.uniq.freeze
    end

    # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
    # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
    # How: Shared suffix list for include_extensions and exclude_extensions — falsy (nil/false) → nil (no gate); empty or all-blank → nil; degenerate "." skipped; bare "rb" → ".rb"; uniq freeze; empty after drops → nil.
    def normalized_extension_suffix_gate(extension_list)
      return nil unless extension_list

      suffixes = Array(extension_list).filter_map do |raw|
        s = raw.to_s.strip
        next if s.empty?

        sfx = s.start_with?(".") ? s : ".#{s}"
        next if sfx == "."

        sfx
      end.uniq
      return nil if suffixes.empty?

      suffixes.freeze
    end

    # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
    # How: Delegate to normalized_extension_suffix_gate ([REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]).
    def normalized_include_extension_suffixes(include_extensions)
      normalized_extension_suffix_gate(include_extensions)
    end

    # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
    # How: Delegate to normalized_extension_suffix_gate ([REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]).
    def normalized_exclude_extension_suffixes(exclude_extensions)
      normalized_extension_suffix_gate(exclude_extensions)
    end

    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # How: nil → nil (no depth gate); Integer and min_depth >= 0 → min_depth; negative or non-Integer → InvalidMinDepthError.
    def normalized_min_depth!(min_depth)
      return nil if min_depth.nil?
      unless min_depth.is_a?(Integer)
        raise InvalidMinDepthError, "Invalid min_depth: must be an Integer or nil (was #{min_depth.class})"
      end
      raise InvalidMinDepthError, "Invalid min_depth: must be non-negative (was #{min_depth})" if min_depth.negative?

      min_depth
    end

    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # How: nil → nil (no upper depth gate); Integer and max_depth >= 0 → max_depth; negative or non-Integer → InvalidMaxDepthError.
    def normalized_max_depth!(max_depth)
      return nil if max_depth.nil?
      unless max_depth.is_a?(Integer)
        raise InvalidMaxDepthError, "Invalid max_depth: must be an Integer or nil (was #{max_depth.class})"
      end
      raise InvalidMaxDepthError, "Invalid max_depth: must be non-negative (was #{max_depth})" if max_depth.negative?

      max_depth
    end

    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # How: When both gates are non-nil, require min_depth <= max_depth or raise InvalidSearchDepthRangeError.
    def validate_search_depth_range!(min_depth_gate, max_depth_gate)
      return if min_depth_gate.nil? || max_depth_gate.nil?
      return unless min_depth_gate > max_depth_gate

      raise InvalidSearchDepthRangeError,
            "Invalid search depth range: min_depth (#{min_depth_gate}) cannot be greater than max_depth (#{max_depth_gate})"
    end

    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
    # How: Canonical relative path string from expanded search root to file (forward slashes); nil if not under root (ArgumentError).
    def canonical_relative_file_path_from_search_root(file_absolute_path, expanded_search_root)
      file_pn = Pathname.new(File.expand_path(file_absolute_path.to_s))
      root_pn = Pathname.new(expanded_search_root.to_s)
      canonical_relative_path_string(file_pn.relative_path_from(root_pn).cleanpath)
    rescue ArgumentError
      nil
    end

    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # How: Number of directory levels below search root — count of `/` in canonical_relative_file_path_from_search_root (root-level file → 0); nil rel → 0.
    def file_depth_from_search_root(file_absolute_path, expanded_search_root)
      rel_str = canonical_relative_file_path_from_search_root(file_absolute_path, expanded_search_root)
      return 0 if rel_str.nil?

      rel_str.count("/")
    end

    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
    # How: True if any path segment starts with '.' and is not '.' or '..' (dotfile / dot-directory naming; not platform hidden flags).
    def relative_path_has_hidden_segment?(rel_str)
      return false if rel_str.nil? || rel_str.empty? || rel_str == "."

      rel_str.split("/").any? do |seg|
        seg.start_with?(".") && seg != "." && seg != ".."
      end
    end

    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
    # How: Directory path relative to expanded search root as cleanpath with forward slashes; nil if not under root (e.g. different drive on Windows).
    def directory_relative_to_search_root(directory_absolute_path, expanded_search_root)
      dir = Pathname.new(File.expand_path(directory_absolute_path.to_s))
      root = Pathname.new(expanded_search_root.to_s)
      canonical_relative_path_string(dir.relative_path_from(root).cleanpath)
    rescue ArgumentError
      nil
    end

    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
    # How: Stable relative string for set membership (forward slashes; root stays ".", no trailing slash on others).
    def canonical_relative_path_string(pathname)
      s = pathname.cleanpath.to_s.tr("\\", "/")
      return "." if s == "."

      s.delete_prefix("./") while s.start_with?("./")
      s.sub(%r{/\z}, "")
    end

    # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
    # How: Compile each non-empty unique pattern with Regexp.new before traversal; RegexpError → InvalidExcludeDirRegexError; nil/empty → frozen empty array.
    def compiled_exclude_dir_relative_path_regexes!(pattern_strings)
      return [].freeze if pattern_strings.nil?

      patterns = Array(pattern_strings).map { |s| s.to_s.strip }.reject(&:empty?).uniq
      return [].freeze if patterns.empty?

      patterns.map do |pat|
        Regexp.new(pat)
      rescue RegexpError => e
        raise InvalidExcludeDirRegexError, "Invalid exclude-directory regex: #{e.message}"
      end.freeze
    end

    # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: When after_time is set and time_field is :modified, return coerced Time lower bound; else nil (no mtime filter).
    def modified_time_lower_bound_time(after_time, time_field)
      return nil if after_time.nil? || time_field != :modified

      coerce_time_bound(after_time, :lower)
    end

    # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: When before_time is set and time_field is :modified, return coerced Time upper bound; else nil (no mtime upper filter).
    def modified_time_upper_bound_time(before_time, time_field)
      return nil if before_time.nil? || time_field != :modified

      coerce_time_bound(before_time, :upper)
    end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: When after_time is set and time_field is :created, return coerced Time lower bound; else nil.
    def created_time_lower_bound_time(after_time, time_field)
      return nil if after_time.nil? || time_field != :created

      coerce_time_bound(after_time, :lower)
    end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: When before_time is set and time_field is :created, return coerced Time upper bound; else nil.
    def created_time_upper_bound_time(before_time, time_field)
      return nil if before_time.nil? || time_field != :created

      coerce_time_bound(before_time, :upper)
    end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # How: When time_field is :created and a bound is active, probe File.birthtime under root before Find; failure → CreatedTimeUnavailableError.
    #      Probe removal: on successful read, File.unlink PROPAGATES I/O errors. After any raised error from write/read, unlink is best-effort
    #      (SystemCallError swallowed) so cleanup does not mask the primary exception ([REQ-TREEGREP_CREATED_TIME_BOUNDS] unavailable wording).
    def ensure_created_time_supported_if_needed!(expanded_search_root, time_field, after_time, before_time)
      return unless time_field == :created
      return if after_time.nil? && before_time.nil?

      probe = File.join(expanded_search_root.to_s, ".treegrep_created_probe.#{Process.pid}.#{rand(1_000_000)}")
      begin
        File.write(probe, "")
        read_birthtime_for_bounds!(probe)
      rescue StandardError => primary
        unlink_created_time_probe!(probe, propagate_unlink_errors: false)
        raise primary
      else
        unlink_created_time_probe!(probe, propagate_unlink_errors: true)
      end
    end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # How: Remove probe file when present. propagate_unlink_errors false → swallow SystemCallError (cleanup after
    #      primary failure must not mask semantic errors). true → PROPAGATE unlink I/O (success path).
    def unlink_created_time_probe!(probe, propagate_unlink_errors:)
      return unless probe && File.exist?(probe)

      File.unlink(probe)
    rescue SystemCallError
      raise if propagate_unlink_errors

      nil
    end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # How: Shared birthtime read for probe and per-file :created bounds; map unsupported FS errors to CreatedTimeUnavailableError (same message as legacy probe path).
    def read_birthtime_for_bounds!(path)
      File.birthtime(path)
    rescue NotImplementedError, Errno::ENOTSUP, Errno::EOPNOTSUPP => e
      raise CreatedTimeUnavailableError,
            "Created time is unavailable for this file system (#{e.class}: #{e.message})"
    end

    # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
    # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
    # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
    # How: :created → read_birthtime_for_bounds!; :modified (and other) → File.mtime; mtime errors propagate (traverse handles EACCES/EPERM only) so mtime ENOTSUP is not mislabeled as created-time unavailable ([REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] propagate non-permission stat failures).
    def file_time_for_search_bounds!(path, time_field)
      if time_field == :created
        read_birthtime_for_bounds!(path)
      else
        File.mtime(path)
      end
    end

    # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
    # How: When both bounds are present, require lower <= upper (closed range); else InvalidModifiedTimeRangeError before Find.
    #      Message includes coerced lower/upper instants so date-only inputs are diagnosable ([REQ-TREEGREP_MODIFIED_TIME_RANGE]; S09.GREEN).
    def validate_modified_time_closed_range!(lower_bound, upper_bound)
      return if lower_bound.nil? || upper_bound.nil?
      return if lower_bound <= upper_bound

      raise InvalidModifiedTimeRangeError,
            format("Invalid time range: after_time is after before_time (coerced lower %s > coerced upper %s)",
                   lower_bound, upper_bound)
    end

    # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
    # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: Time as full instant; Date → local day start (:lower) or local end-of-day (:upper); String → Date.parse then same; else to_time; unknown → ArgumentError. Zone-offset parsing out of scope ([REQ-TREEGREP_DATE_ONLY_TIME_BOUND]).
    def coerce_time_bound(value, bound_kind)
      case value
      when Time
        value
      when Date
        bound_kind == :lower ? date_to_local_day_start(value) : date_to_local_day_end(value)
      when String
        coerce_string_time_bound!(value, bound_kind)
      else
        if value.respond_to?(:to_time)
          value.to_time
        else
          raise ArgumentError,
                "SearchRoot: time bound must be a Time, Date, String, or object responding to #to_time"
        end
      end
    end

    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: Strip; empty → InvalidTimeBoundError; Date.parse → coerce_time_bound(Date, bound_kind); parse failure → InvalidTimeBoundError.
    def coerce_string_time_bound!(str, bound_kind)
      s = str.to_s.strip
      raise InvalidTimeBoundError, "Invalid time bound: empty string" if s.empty?

      d = Date.parse(s)
      coerce_time_bound(d, bound_kind)
    rescue InvalidTimeBoundError
      raise
    rescue *TIME_BOUND_PARSE_ERRORS => e
      raise InvalidTimeBoundError, "Invalid time bound: #{e.message}"
    end

    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: Local midnight at start of calendar date (process default time zone).
    def date_to_local_day_start(date)
      Time.new(date.year, date.month, date.day, 0, 0, 0)
    end

    # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
    # How: Latest representable subsecond in local 23:59:59 on that calendar date.
    def date_to_local_day_end(date)
      Time.new(date.year, date.month, date.day, 23, 59, 59.999999999)
    end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: git -C search_root rev-parse --show-toplevel via GIT_OPEN3_ENV; expand path; NotAGitRepositoryError on failure ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
    def git_repository_toplevel!(search_root_expanded)
      root = search_root_expanded.to_s
      top_out, top_err, top_st = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", root, "rev-parse", "--show-toplevel")
      unless top_st.success? && !top_out.strip.empty?
        msg = top_err.to_s.strip
        msg = "not a git repository" if msg.empty?
        raise NotAGitRepositoryError, msg
      end

      File.expand_path(top_out.strip)
    end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # How: ls-files -z at toplevel → Set of tracked repo-relative paths ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).
    def git_tracked_relative_paths_set!(search_root_expanded)
      top = git_repository_toplevel!(search_root_expanded)
      ls_out, ls_err, ls_st = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "ls-files", "-z")
      unless ls_st.success?
        msg = ls_err.to_s.strip
        msg = "git ls-files failed" if msg.empty?
        raise NotAGitRepositoryError, msg
      end

      set = ls_out.split("\0", -1).reject(&:empty?).to_set
      [set, top]
    end

    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # How: ls-files --others --exclude-standard -z at toplevel via GIT_OPEN3_ENV → Set of untracked non-ignored paths ([REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]).
    def git_untracked_relative_paths_set!(search_root_expanded)
      top = git_repository_toplevel!(search_root_expanded)
      ls_out, ls_err, ls_st = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "ls-files", "--others", "--exclude-standard", "-z")
      unless ls_st.success?
        msg = ls_err.to_s.strip
        msg = "git ls-files --others failed" if msg.empty?
        raise NotAGitRepositoryError, msg
      end

      set = ls_out.split("\0", -1).reject(&:empty?).to_set
      [set, top]
    end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # How: git diff --cached --name-only -z at toplevel → Set of repo-relative paths with staged changes (index vs HEAD) ([REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]).
    def git_staged_relative_paths_set!(search_root_expanded)
      top = git_repository_toplevel!(search_root_expanded)
      out, err, st = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "diff", "--cached", "--name-only", "-z")
      unless st.success?
        msg = err.to_s.strip
        msg = "git diff --cached failed" if msg.empty?
        raise NotAGitRepositoryError, msg
      end

      set = out.split("\0", -1).reject(&:empty?).to_set
      [set, top]
    end

    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # How: git diff --name-only -z at toplevel → Set of tracked repo-relative paths whose working tree differs from index ([REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]); untracked paths are not listed by this diff.
    def git_modified_unstaged_relative_paths_set!(search_root_expanded)
      top = git_repository_toplevel!(search_root_expanded)
      out, err, st = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "diff", "--name-only", "-z")
      unless st.success?
        msg = err.to_s.strip
        msg = "git diff --name-only failed" if msg.empty?
        raise NotAGitRepositoryError, msg
      end

      set = out.split("\0", -1).reject(&:empty?).to_set
      [set, top]
    end

    # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # How: Union of GIT_STAGED_RELATIVE_PATHS_SET and GIT_MODIFIED_UNSTAGED_RELATIVE_PATHS_SET ([REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]); paths in both appear once in the Set.
    def git_staged_and_modified_relative_paths_set!(search_root_expanded)
      staged_set, top = git_staged_relative_paths_set!(search_root_expanded)
      wt_set, = git_modified_unstaged_relative_paths_set!(search_root_expanded)
      [staged_set | wt_set, top]
    end

    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # How: Parse git name-status lines (diff-tree / git log --name-status). touched = A/M/T/U and (when include_renamed) both R/C paths; deleted = D paths and (when !include_renamed) R/C sources. include_deleted false → touched − deleted; true → touched ∪ deleted ([REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]).
    def git_commit_paths_set_from_name_status_output(out, include_deleted:, include_renamed: true)
      touched = Set.new
      deleted = Set.new
      out.each_line do |line|
        line = line.strip
        next if line.empty?

        parts = line.split("\t", -1)
        status = parts[0]
        next if status.nil? || status.empty?

        kind = status[0]
        case kind
        when "D"
          p = parts[1]
          deleted << p if p && !p.empty?
        when "R", "C"
          oldp = parts[1]
          newp = parts[2]
          if include_renamed
            touched << oldp if oldp && !oldp.empty?
            touched << newp if newp && !newp.empty?
          else
            deleted << oldp if oldp && !oldp.empty?
            touched << newp if newp && !newp.empty?
          end
        when "A", "M", "T", "U"
          p = parts[1]
          touched << p if p && !p.empty?
        else
          p = parts[1]
          touched << p if p && !p.empty?
        end
      end
      set = if include_deleted
              touched | deleted
            else
              touched - deleted
            end
      set
    end

    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # How: STRIP(commit_range) then BUILD cmd — PRE GIT_REPOSITORY_TOPLEVEL ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]); git log --pretty=format: --name-status at toplevel with cr as rev-list argument ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] FUNCTION GIT_COMMIT_RANGE_RELATIVE_PATHS_SET); commit_range must be non-empty (validated in SearchRun). Leading dash disambiguated with -- before the range token. Raises SearchRun::InvalidGitCommitRangeError when git log fails (invalid range). POST stdout → GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT ([REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]).
    def git_commit_range_relative_paths_set!(search_root_expanded, commit_range, include_deleted: false, include_renamed: true)
      top = git_repository_toplevel!(search_root_expanded)
      cr = commit_range.to_s.strip
      cmd = ["git", "-C", top, "log", "--pretty=format:", "--name-status"]
      cmd << "--" if cr.start_with?("-")
      cmd << cr
      out, err, st = Open3.capture3(GIT_OPEN3_ENV, *cmd)
      unless st.success?
        msg = err.to_s.strip
        msg = "invalid git commit range: #{cr.inspect}" if msg.empty?
        raise Treegrep::SearchRun::InvalidGitCommitRangeError, msg
      end

      set = git_commit_paths_set_from_name_status_output(out, include_deleted: include_deleted,
                                                         include_renamed: include_renamed)
      [set, top]
    end

    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
    # How: rev-parse --verify ref^{commit} then git diff-tree --root -M --no-commit-id --name-status -r for paths in that commit ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]); -M so renames appear as R/C lines not paired A/D ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]). commit_ref must be non-empty (validated in SearchRun). Raises SearchRun::InvalidGitCommitRefError when the ref does not resolve. include_deleted and include_renamed forwarded to name-status aggregation ([REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]).
    def git_specific_commit_relative_paths_set!(search_root_expanded, commit_ref, include_deleted: false, include_renamed: true)
      top = git_repository_toplevel!(search_root_expanded)
      ref = commit_ref.to_s
      verify_arg = "#{ref}^{commit}"
      oid_out, err_rev, st_rev = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "rev-parse", "--verify", verify_arg)
      unless st_rev.success?
        msg = err_rev.to_s.strip
        msg = "invalid git commit: #{ref.inspect}" if msg.empty?
        raise Treegrep::SearchRun::InvalidGitCommitRefError, msg
      end

      oid = oid_out.strip
      out, err_dt, st_dt = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "diff-tree", "--root", "-M", "--no-commit-id",
                                          "--name-status", "-r", oid)
      unless st_dt.success?
        msg = err_dt.to_s.strip
        msg = "git diff-tree --name-status failed for commit #{oid.inspect}" if msg.empty?
        raise Treegrep::SearchRun::InvalidGitCommitRefError, msg
      end

      set = git_commit_paths_set_from_name_status_output(out, include_deleted: include_deleted,
                                                         include_renamed: include_renamed)
      [set, top]
    end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # How: Path under work tree as git-style forward-slash path; nil if outside toplevel ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]).
    def git_path_relative_to_toplevel(path, toplevel_expanded)
      p = File.expand_path(path.to_s)
      top = File.expand_path(toplevel_expanded.to_s)
      rel = Pathname.new(p).relative_path_from(Pathname.new(top)).cleanpath.to_s
      return nil if rel.start_with?("..")

      rel.tr("\\", "/")
    rescue ArgumentError
      nil
    end

    # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # How: After filesystem walk, for :specific_commit / :commit_range when include_deleted or include_renamed is true, yield absolute paths for repo-relative names in the commit set that are not regular files on disk (e.g. deleted or rename source at tip) so path-based matching can run; reuse depth/extension/hidden gates (file_depth_from_search_root + min/max gates per depth IMPLs); skip when time bounds are active (no working-tree mtime for missing paths). DEBUG: Present files are only emitted from the walk, not duplicated here.
    def each_commit_scope_path_missing_from_worktree(commit_paths_set, git_toplevel, root, emit_missing_worktree_paths,
                                                     follow_symlinks, min_depth_gate, max_depth_gate,
                                                     include_ext_suffixes, exclude_ext_suffixes,
                                                     include_hidden, lower_bound, upper_bound)
      return unless emit_missing_worktree_paths && commit_paths_set && git_toplevel && block_given?

      top = File.expand_path(git_toplevel.to_s)
      commit_paths_set.to_a.sort.each do |rel_git|
        rel = rel_git.to_s.delete_prefix("./")
        abs = File.expand_path(rel.tr("/", File::SEPARATOR), top)
        next if File.file?(abs)
        next if File.directory?(abs)
        next if !follow_symlinks && File.symlink?(abs)

        file_rel = canonical_relative_file_path_from_search_root(abs, root)
        next if file_rel.nil?

        if min_depth_gate || max_depth_gate
          depth = file_depth_from_search_root(abs, root)
          next if min_depth_gate && depth < min_depth_gate
          next if max_depth_gate && depth > max_depth_gate
        end
        if include_ext_suffixes || exclude_ext_suffixes
          bn = File.basename(abs)
          if include_ext_suffixes
            next unless include_ext_suffixes.any? { |sfx| bn.end_with?(sfx) }
          end
          if exclude_ext_suffixes
            next if exclude_ext_suffixes.any? { |sfx| bn.end_with?(sfx) }
          end
        end
        # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
        # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
        # How: Supplemental missing-worktree iterator — same hidden-segment skip as regular file branch in traverse_for_search when include_hidden is false ([REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]).
        unless include_hidden
          next if file_rel && relative_path_has_hidden_segment?(file_rel)
        end
        next if lower_bound || upper_bound

        yield abs
      end
    end

    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # How: rev-parse commit_ref^{commit} then git cat-file -p OID:relpath for blob bytes at that commit tree ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]); nil when path is outside repo, ref invalid, or path missing in snapshot. Public for SearchMatch + tests.
    def git_file_blob_at_commit!(search_root_expanded, commit_ref, absolute_path)
      top = git_repository_toplevel!(search_root_expanded)
      rel = git_path_relative_to_toplevel(absolute_path, top)
      return nil if rel.nil? || rel.to_s.empty?

      ref = commit_ref.to_s.strip
      return nil if ref.empty?

      rel_fs = rel.tr("\\", "/")
      verify_arg = "#{ref}^{commit}"
      oid_out, _err_rev, st_rev = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "rev-parse", "--verify",
                                                 verify_arg)
      return nil unless st_rev.success?

      oid = oid_out.strip
      spec = "#{oid}:#{rel_fs}"
      out, _err, st = Open3.capture3(GIT_OPEN3_ENV, "git", "-C", top, "cat-file", "-p", spec)
      return nil unless st.success?

      out
    end

    private_class_method :canonical_directory_path, :canonical_relative_path_string, :coerce_string_time_bound!,
                         :coerce_time_bound, :compiled_exclude_dir_relative_path_regexes!,
                         :created_time_lower_bound_time, :created_time_upper_bound_time,
                         :date_to_local_day_end, :date_to_local_day_start, :default_branch_effective_root,
                         :directory_child_names_or_nil, :directory_traversal_pruned?,
                         :canonical_relative_file_path_from_search_root, :directory_relative_to_search_root,
                         :display_path, :empty_user_root?,
                         :ensure_created_time_supported_if_needed!, :existing_non_directory_path?,
                         :file_depth_from_search_root, :file_time_for_search_bounds!, :modified_time_lower_bound_time,
                         :modified_time_upper_bound_time, :normalized_exclude_extension_suffixes,
                         :normalized_extension_suffix_gate, :normalized_include_extension_suffixes,
                         :normalized_max_depth!, :normalized_min_depth!,
                         :validate_search_depth_range!,
                         :normalized_exclude_dir_basenames, :normalized_exclude_dir_relative_paths,
                         :read_birthtime_for_bounds!, :relative_path_has_hidden_segment?,
                         :resolve_explicit_search_root,
                         :validate_modified_time_closed_range!, :validate_process_cwd!,
                         :git_repository_toplevel!, :git_tracked_relative_paths_set!,
                         :git_untracked_relative_paths_set!, :git_staged_relative_paths_set!,
                         :git_modified_unstaged_relative_paths_set!, :git_staged_and_modified_relative_paths_set!,
                         :git_commit_paths_set_from_name_status_output,
                         :git_commit_range_relative_paths_set!, :git_specific_commit_relative_paths_set!,
                         :git_path_relative_to_toplevel, :each_commit_scope_path_missing_from_worktree,
                         :unlink_created_time_probe!
  end
end
