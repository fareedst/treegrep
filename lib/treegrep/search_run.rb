# frozen_string_literal: true

require "json"
require "yaml"
require_relative "content_text_match"

module Treegrep
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  module SearchRun
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: VALIDATE_SEARCH_RUN_QUERIES — typed failure when both queries inactive ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
    class EmptySearchQueriesError < StandardError; end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # How: Typed failure when filename_match_options or content_match_options requests invert_match without an active query on that dimension ([REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]).
    class InvalidSearchRunOptionError < StandardError; end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
    # How: output_mode must be nil, :text, :json, or :yaml ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
    class InvalidOutputModeError < StandardError; end

    # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
    # How: sort_results must be nil, :path, :modified, or :created ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
    class InvalidSortResultsError < StandardError; end

    # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
    # How: Raised when sort_results :created but birthtime cannot be read for a match path ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
    class SortResultsCreationTimeUnavailableError < StandardError; end

    # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
    # How: absolute_paths must be true, false, or nil ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
    class InvalidAbsolutePathsFlagError < StandardError; end

    # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
    # How: text_style must be nil, :plain, or :grouped ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
    class InvalidTextStyleError < StandardError; end

    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
    # How: history_content_source :commit_snapshot with git_scope :commit_range — explicitly unsupported until range snapshot semantics exist ([REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]).
    class UnsupportedSearchRunOptionError < StandardError; end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
    # How: Typed failure when max_results is set but not a positive Integer ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]).
    class InvalidMaxResultsError < StandardError; end

    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
    # How: Typed failure when permission_behavior is not a supported symbol or nil ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
    class InvalidPermissionBehaviorError < StandardError; end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: Typed failure when git_scope is not a supported symbol ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]); use MissingGitCommitRefError / InvalidGitCommitRefError for :specific_commit and MissingGitCommitRangeError / InvalidGitCommitRangeError for :commit_range ([IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
    class InvalidGitScopeError < StandardError; end

    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # How: Typed failure when git_scope is :specific_commit but commit_ref is missing or blank ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]).
    class MissingGitCommitRefError < StandardError; end

    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # How: Typed failure when commit_ref does not resolve to a commit ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]).
    class InvalidGitCommitRefError < StandardError; end

    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: Typed failure when git_scope is :commit_range but commit_range is missing or blank ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
    class MissingGitCommitRangeError < StandardError; end

    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: Typed failure when commit_range is not a valid revision range for git log ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
    class InvalidGitCommitRangeError < StandardError; end

    # [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
    class InvalidDirectoryOnlyQueryCompositionError < StandardError; end

    module_function

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: NAME_QUERY_ACTIVE — non-empty file-name query after strip; dual of FILE_NAME_TEXT_KEEP strip-empty no-op boundary.
    def name_query_active?(filename_query)
      !filename_query.to_s.strip.empty?
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: CONTENT_QUERY_ACTIVE — same predicate as ContentTextMatch.content_filter_active?.
    def content_query_active?(content_query)
      ContentTextMatch.content_filter_active?(content_query)
    end

    # [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
    def directory_query_active?(directory_query)
      !directory_query.to_s.strip.empty?
    end

    # [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
    def validate_directory_only_search_run_queries!(directory_query, filename_query, content_query)
      unless directory_query_active?(directory_query)
        raise ArgumentError,
              "directory query required for directory-only search (non-empty after strip)"
      end
      return unless name_query_active?(filename_query) || content_query_active?(content_query)

      raise InvalidDirectoryOnlyQueryCompositionError,
            "directory query cannot be combined with file-name or content queries"
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # How: VALIDATE_SEARCH_RUN_QUERIES — both inactive → EmptySearchQueriesError before traverse; invert_match in filename_match_options without active name query → InvalidSearchRunOptionError; invert_match in content_match_options without active content query → InvalidSearchRunOptionError.
    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
    # How: nil or :text → :text; :json → :json; :yaml → :yaml; else InvalidOutputModeError ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
    def validate_output_mode!(output_mode)
      return :text if output_mode.nil? || output_mode == :text

      return :json if output_mode == :json

      return :yaml if output_mode == :yaml

      raise InvalidOutputModeError,
            "output_mode must be nil, :text, :json, or :yaml (got #{output_mode.inspect})"
    end

    # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
    # How: nil → discovery order; :path → ascending path; :modified → ascending File.mtime; :created → ascending birthtime ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
    def validate_sort_results!(sort_results)
      return nil if sort_results.nil?

      return :path if sort_results == :path

      return :modified if sort_results == :modified

      return :created if sort_results == :created

      raise InvalidSortResultsError,
            "sort_results must be nil, :path, :modified, or :created (got #{sort_results.inspect})"
    end

    # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
    # How: nil or :plain → :plain; :grouped → :grouped ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
    def validate_text_style!(text_style)
      return :plain if text_style.nil? || text_style == :plain

      return :grouped if text_style == :grouped

      raise InvalidTextStyleError,
            "text_style must be nil, :plain, or :grouped (got #{text_style.inspect})"
    end

    # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
    # How: Backslash first, then control chars — grouped body stays one physical line ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
    def escape_text_listing_body_for_grouped(line_text)
      s = line_text.to_s
      # Block form avoids replacement-string backslash rules for doubling literal `\` ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
      s.gsub("\\") { "\\\\" }.gsub("\r", "\\r").gsub("\n", "\\n").gsub("\t", "\\t")
    end

    # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
    # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
    # How: Group by path; blank line between files; path header + indented line_number TAB escaped body; optional ANSI when text_color ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]).
    def build_grouped_content_listing_lines(records, text_color: false)
      lines = []
      prev_path = nil
      Array(records).each do |rec|
        p = rec["path"].to_s
        if p != prev_path
          lines << "" unless prev_path.nil?
          lines << format_grouped_content_path_line(p, text_color: text_color)
          prev_path = p
        end
        lines << format_grouped_content_hit_line(rec["line_number"], rec["line"], text_color: text_color)
      end
      lines
    end

    TEXT_ANSI_RESET = "\e[0m"
    TEXT_ANSI_BOLD = "\e[1m"
    TEXT_ANSI_DIM = "\e[2m"
    TEXT_ANSI_CYAN = "\e[36m"
    private_constant :TEXT_ANSI_RESET, :TEXT_ANSI_BOLD, :TEXT_ANSI_DIM, :TEXT_ANSI_CYAN

    def format_grouped_content_path_line(path, text_color: false)
      return path unless text_color

      "#{TEXT_ANSI_CYAN}#{TEXT_ANSI_BOLD}#{path}#{TEXT_ANSI_RESET}"
    end
    private :format_grouped_content_path_line

    def format_grouped_content_hit_line(line_number, line_text, text_color: false)
      body = escape_text_listing_body_for_grouped(line_text)
      num = line_number.to_i
      base = "  #{num}\t#{body}"
      return base unless text_color

      "  #{TEXT_ANSI_DIM}#{num}#{TEXT_ANSI_RESET}\t#{body}"
    end
    private :format_grouped_content_hit_line

    # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
    # How: nil/false → false; true → true ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
    def validate_absolute_paths!(absolute_paths)
      return false if absolute_paths.nil? || absolute_paths == false

      return true if absolute_paths == true

      raise InvalidAbsolutePathsFlagError,
            "absolute_paths must be true, false, or nil (got #{absolute_paths.inspect})"
    end

    # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
    # How: File.expand_path only — not File.realpath ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
    def match_path_for_output(path, effective_root, absolute_paths)
      s = path.to_s
      return s unless absolute_paths

      File.expand_path(s, effective_root.to_s)
    end

    # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
    # How: File.stat(path).birthtime — no silent fallback ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
    def file_creation_time_for_sort!(path_str)
      p = path_str.to_s
      File.stat(p).birthtime
    rescue NotImplementedError => e
      raise SortResultsCreationTimeUnavailableError,
            "sort_results :created requires file creation time (birthtime), which is not available for #{p.inspect}: #{e.message}"
    rescue SystemCallError => e
      raise SortResultsCreationTimeUnavailableError,
            "cannot read file creation time for #{p.inspect}: #{e.class}: #{e.message}"
    end

    # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
    # How: Filesystem mtime for sort key; SystemCallError → Time.at(0) so order stays deterministic ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]).
    def path_mtime_sort_key(path_str)
      p = path_str.to_s
      [File.mtime(p), p]
    rescue SystemCallError
      [Time.at(0), p]
    end

    # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
    # How: mtime then path then line_number — ties on mtime fall back to path ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]).
    def match_record_mtime_sort_key(record)
      p = record["path"].to_s
      ln = (record["line_number"] || 0).to_i
      [File.mtime(p), p, ln]
    rescue SystemCallError
      [Time.at(0), p, ln]
    end

    # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
    # How: :path → path then line_number; :modified → mtime then path then line_number; :created → birthtime then path then line_number ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
    def apply_sort_results_to_match_records(records, sort_results)
      return records if sort_results.nil?

      case sort_results
      when :path
        records.sort_by { |r| [r["path"].to_s, (r["line_number"] || 0).to_i] }
      when :modified
        records.sort_by { |r| match_record_mtime_sort_key(r) }
      when :created
        cache = {}
        records.each do |r|
          p = r["path"].to_s
          cache[p] = file_creation_time_for_sort!(p) unless cache.key?(p)
        end
        records.sort_by do |r|
          p = r["path"].to_s
          ln = (r["line_number"] || 0).to_i
          [cache[p], p, ln]
        end
      else
        records
      end
    end

    # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
    # How: Deduped path strings sorted by sort_results ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
    def sort_filename_listing_lines(lines, sort_results)
      case sort_results
      when :path
        lines.sort
      when :modified
        lines.sort_by { |p| path_mtime_sort_key(p) }
      when :created
        cache = {}
        lines.each do |line|
          p = line.to_s
          cache[p] = file_creation_time_for_sort!(p) unless cache.key?(p)
        end
        lines.sort_by { |p| ps = p.to_s; [cache[ps], ps] }
      else
        lines
      end
    end

    def validate_search_run_queries!(filename_query, content_query, filename_match_options: {}, content_match_options: {})
      fn_opts = filename_match_options || {}
      co_opts = content_match_options || {}
      unless name_query_active?(filename_query) || content_query_active?(content_query)
        raise EmptySearchQueriesError,
              "File-name and content queries cannot both be empty or whitespace-only"
      end

      if fn_opts[:invert_match] && !name_query_active?(filename_query)
        raise InvalidSearchRunOptionError,
              "invert_match in filename_match_options requires an active file-name query (non-empty after strip)"
      end

      return unless co_opts[:invert_match]

      return if content_query_active?(content_query)

      raise InvalidSearchRunOptionError,
            "invert_match in content_match_options requires an active content query (non-empty after strip)"
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
    # How: VALIDATE_MAX_RESULTS — nil means unlimited; else positive Integer required ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH] max_results 0 boundary).
    def validate_max_results!(max_results)
      return if max_results.nil?

      return if max_results.is_a?(Integer) && max_results >= 1

      raise InvalidMaxResultsError,
            "max_results must be a positive integer or nil (got #{max_results.inspect})"
    end

    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
    # How: nil, absent, :fail, or :fail_fast → canonical :fail_fast; :warn_and_continue and :silent_skip accepted ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
    def normalize_permission_behavior(permission_behavior)
      b = permission_behavior.nil? ? :fail_fast : permission_behavior
      b == :fail ? :fail_fast : b
    end

    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
    # How: Validates normalize_permission_behavior output; :fail is accepted and normalized to :fail_fast ([REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
    def validate_permission_behavior!(permission_behavior)
      b = normalize_permission_behavior(permission_behavior)
      return b if %i[fail_fast warn_and_continue silent_skip].include?(b)

      raise InvalidPermissionBehaviorError,
            "permission_behavior must be :fail, :fail_fast, :warn_and_continue, :silent_skip, or nil (got #{permission_behavior.inspect})"
    end

    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
    # How: true when EACCES/EPERM on content or time metadata reads should not abort the run ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
    def read_permission_failure_soft?(permission_behavior)
      b = normalize_permission_behavior(permission_behavior)
      %i[warn_and_continue silent_skip].include?(b)
    end

    # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: nil or :all → no Git filter; :tracked → git ls-files; :untracked → git ls-files --others --exclude-standard; :staged → git diff --cached --name-only; :modified_unstaged → git diff --name-only (working tree vs index); :staged_and_modified → union of staged and modified-unstaged path sets; :specific_commit → requires non-empty commit_ref; :commit_range → requires non-empty commit_range ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
    def validate_git_scope!(git_scope, commit_ref: nil, commit_range: nil)
      return nil if git_scope.nil? || git_scope == :all

      return :tracked if git_scope == :tracked

      return :untracked if git_scope == :untracked

      return :staged if git_scope == :staged

      return :modified_unstaged if git_scope == :modified_unstaged

      return :staged_and_modified if git_scope == :staged_and_modified

      if git_scope == :specific_commit
        ref = commit_ref.to_s.strip
        if ref.empty?
          raise MissingGitCommitRefError,
                "commit_ref is required when git_scope is :specific_commit (missing parameter)"
        end

        return :specific_commit
      end

      if git_scope == :commit_range
        cr = commit_range.to_s.strip
        if cr.empty?
          raise MissingGitCommitRangeError,
                "commit_range is required when git_scope is :commit_range (missing parameter)"
        end

        return :commit_range
      end

      raise InvalidGitScopeError,
            "git_scope must be nil, :all, :tracked, :untracked, :staged, :modified_unstaged, :staged_and_modified, :specific_commit, or :commit_range (got #{git_scope.inspect})"
    end

    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
    # How: nil or false → include_deleted false (deleted paths excluded from commit-based path sets); true → include git-reported delete paths; other values → InvalidSearchRunOptionError ([REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]). SearchRoot.traverse_for_search calls this only when git_scope is :specific_commit or :commit_range; other scopes ignore the kwarg without validating it.
    def validate_include_deleted!(include_deleted)
      return false if include_deleted.nil? || include_deleted == false
      return true if include_deleted == true

      raise InvalidSearchRunOptionError,
            "include_deleted must be true, false, or nil (got #{include_deleted.inspect})"
    end

    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
    # How: nil or true → include_renamed true (rename/copy source and target paths both in commit path sets); false → only target in touched, source treated like a deletion for set math ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]). SearchRoot.traverse_for_search validates only for :specific_commit or :commit_range.
    def validate_include_renamed!(include_renamed)
      return true if include_renamed.nil? || include_renamed == true
      return false if include_renamed == false

      raise InvalidSearchRunOptionError,
            "include_renamed must be true, false, or nil (got #{include_renamed.inspect})"
    end

    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
    # How: nil or :working_tree_only → :working_tree_only; :commit_snapshot with :specific_commit → :commit_snapshot (git cat-file — [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]); :commit_snapshot with :commit_range → UnsupportedSearchRunOptionError ([REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]); other :commit_snapshot git_scope → InvalidSearchRunOptionError ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). Pass git_scope from validate_git_scope! when validating commit-based scopes ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
    def validate_history_content_source!(history_content_source, git_scope:)
      return :working_tree_only if history_content_source.nil? || history_content_source == :working_tree_only

      if history_content_source == :commit_snapshot
        return :commit_snapshot if git_scope == :specific_commit

        if git_scope == :commit_range
          raise UnsupportedSearchRunOptionError,
                "history_content_source :commit_snapshot is not supported for git_scope :commit_range"
        end

        raise InvalidSearchRunOptionError,
              "history_content_source :commit_snapshot requires git_scope :specific_commit (got #{git_scope.inspect})"
      end

      raise InvalidSearchRunOptionError,
            "history_content_source must be nil, :working_tree_only, or :commit_snapshot (got #{history_content_source.inspect})"
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
    # How: Shared git/history/snapshot resolution and permission/unreadable_skipped normalization for traverse + PATH_MATCHES_SEARCH_RUN + content hit reads ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
    def match_transport_for_each_matching_path(git_scope:, commit_ref:, commit_range:, history_content_source:,
                                               permission_behavior:, unreadable_skipped:)
      git_scope_n = validate_git_scope!(git_scope, commit_ref: commit_ref, commit_range: commit_range)
      history_content_for_match = if git_scope_n == :specific_commit || git_scope_n == :commit_range
                                    validate_history_content_source!(history_content_source, git_scope: git_scope_n)
                                  end
      snapshot_ref = (history_content_for_match == :commit_snapshot) ? commit_ref.to_s.strip : nil
      perm = validate_permission_behavior!(permission_behavior)
      skipped = unreadable_skipped
      skipped = [] if perm == :warn_and_continue && skipped.nil?
      [history_content_for_match, snapshot_ref, perm, skipped]
    end

    # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
    # How: One output line per content hit: path, 1-based line number, matching line text ([REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]).
    def format_content_match_text_line(path, line_number, line_text)
      "#{path}:#{line_number}:#{line_text}"
    end

    # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
    # How: Collapse duplicate path strings to first occurrence; order preserved ([REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] duplicate path boundary).
    def uniq_text_listing_lines(lines)
      seen = {}
      out = []
      Array(lines).each do |s|
        k = s.to_s
        next if seen[k]

        seen[k] = true
        out << k
      end
      out
    end

    # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: Requires active name query and inactive content query; EACH_MATCHING_PATH yields paths; string paths deduped ([REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]). text_style :grouped inserts blank lines between paths ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
    def collect_filename_only_text_listing_lines(effective_root, filename_query, content_query, **kwargs)
      unless name_query_active?(filename_query) && !content_query_active?(content_query)
        raise ArgumentError,
              "filename-only text listing requires an active filename query and inactive content query"
      end

      require_relative "search_root" unless defined?(Treegrep::SearchRoot)

      kw = kwargs.dup
      text_style = validate_text_style!(kw.delete(:text_style))
      kw.delete(:text_color)
      sort_results = validate_sort_results!(kw.delete(:sort_results))
      absolute_paths = validate_absolute_paths!(kw.delete(:absolute_paths))

      lines = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective_root, filename_query, content_query, **kw
      ) do |path|
        lines << match_path_for_output(path, effective_root, absolute_paths)
      end

      lines = uniq_text_listing_lines(lines)
      lines = sort_filename_listing_lines(lines, sort_results)
      return lines if text_style != :grouped

      # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
      # How: One path per line with blank separator rows between paths ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
      out = []
      lines.each_with_index do |p, i|
        out << "" if i.positive?
        out << p
      end
      out
    end

    # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: Requires active content query; EACH_MATCHING_PATH + CONTENT_HITS; non-invert Array hits → records with kind content ([REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
    def collect_content_match_hit_records(effective_root, filename_query, content_query, **kwargs)
      unless content_query_active?(content_query)
        raise ArgumentError,
              "content match hit collection requires an active content query"
      end

      require_relative "search_match" unless defined?(Treegrep::SearchMatch)
      require_relative "search_root" unless defined?(Treegrep::SearchRoot)

      kw = kwargs.dup
      sort_results = validate_sort_results!(kw.delete(:sort_results))
      absolute_paths = validate_absolute_paths!(kw.delete(:absolute_paths))
      kw.delete(:text_style)
      kw.delete(:text_color)
      fn = kw.delete(:filename_match_options) || {}
      co = kw.delete(:content_match_options) || {}
      ml = kw.delete(:match_logic) || :and
      perm = validate_permission_behavior!(kw.fetch(:permission_behavior, :fail_fast))
      kw[:permission_behavior] = perm
      kw[:unreadable_skipped] = [] if perm == :warn_and_continue && kw[:unreadable_skipped].nil?

      history_content_for_match, snapshot_ref, = match_transport_for_each_matching_path(
        git_scope: kw[:git_scope], commit_ref: kw[:commit_ref], commit_range: kw[:commit_range],
        history_content_source: kw[:history_content_source],
        permission_behavior: perm,
        unreadable_skipped: kw[:unreadable_skipped]
      )

      out = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective_root, filename_query, content_query,
        filename_match_options: fn, content_match_options: co, match_logic: ml, **kw
      ) do |path|
        hits = Treegrep::SearchMatch.content_hits_for_search_run_path(
          path, content_query, co, perm,
          history_content_source: history_content_for_match,
          commit_snapshot_ref: snapshot_ref,
          content_git_anchor_root: effective_root
        )
        next unless hits.is_a?(Array)
        next if co[:invert_match]

        disp = match_path_for_output(path, effective_root, absolute_paths)
        hits.each do |h|
          out << {
            "path" => disp,
            "line_number" => h[:line_number],
            "line" => h[:line],
            "kind" => "content"
          }
        end
      end

      apply_sort_results_to_match_records(out, sort_results)
    end

    # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: Delegates to collect_content_match_hit_records; plain → path:line:text; grouped → path headers + escaped hit lines ([REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
    def collect_content_match_text_listing_lines(effective_root, filename_query, content_query, **kwargs)
      kw = kwargs.dup
      text_style = validate_text_style!(kw.delete(:text_style))
      text_color = kw.delete(:text_color) == true
      records = collect_content_match_hit_records(effective_root, filename_query, content_query, **kw)
      case text_style
      when :grouped
        build_grouped_content_listing_lines(records, text_color: text_color)
      else
        records.map do |rec|
          format_content_match_text_line(rec["path"], rec["line_number"], rec["line"])
        end
      end
    end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
    # How: Filename-only path set as JSON records with kind filename ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    def collect_directory_only_text_listing_lines(effective_root, directory_query, **kwargs)
      validate_directory_only_search_run_queries!(directory_query, "", "")

      require_relative "search_root" unless defined?(Treegrep::SearchRoot)

      kw = kwargs.dup
      text_style = validate_text_style!(kw.delete(:text_style))
      kw.delete(:text_color)
      sort_results = validate_sort_results!(kw.delete(:sort_results))
      absolute_paths = validate_absolute_paths!(kw.delete(:absolute_paths))

      lines = []
      Treegrep::SearchRoot.each_matching_directory_path_after_validating_queries(
        effective_root, directory_query, **kw
      ) do |path|
        lines << match_path_for_output(path, effective_root, absolute_paths)
      end

      lines = uniq_text_listing_lines(lines)
      lines = sort_filename_listing_lines(lines, sort_results)
      return lines if text_style != :grouped

      out = []
      lines.each_with_index do |p, i|
        out << "" if i.positive?
        out << p
      end
      out
    end

    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    def collect_directory_only_match_records(effective_root, directory_query, **kwargs)
      validate_directory_only_search_run_queries!(directory_query, "", "")

      require_relative "search_root" unless defined?(Treegrep::SearchRoot)

      kw = kwargs.dup
      sort_results = validate_sort_results!(kw.delete(:sort_results))
      absolute_paths = validate_absolute_paths!(kw.delete(:absolute_paths))
      kw.delete(:text_style)
      kw.delete(:text_color)

      paths = []
      Treegrep::SearchRoot.each_matching_directory_path_after_validating_queries(
        effective_root, directory_query, **kw
      ) do |path|
        paths << match_path_for_output(path, effective_root, absolute_paths)
      end

      records = uniq_text_listing_lines(paths).map { |p| { "path" => p, "kind" => "directory" } }
      apply_sort_results_to_match_records(records, sort_results)
    end

    def collect_filename_only_match_records(effective_root, filename_query, content_query, **kwargs)
      unless name_query_active?(filename_query) && !content_query_active?(content_query)
        raise ArgumentError,
              "filename-only match records require an active filename query and inactive content query"
      end

      require_relative "search_root" unless defined?(Treegrep::SearchRoot)

      kw = kwargs.dup
      sort_results = validate_sort_results!(kw.delete(:sort_results))
      absolute_paths = validate_absolute_paths!(kw.delete(:absolute_paths))
      kw.delete(:text_style)
      kw.delete(:text_color)

      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective_root, filename_query, content_query, **kw
      ) do |path|
        paths << match_path_for_output(path, effective_root, absolute_paths)
      end

      records = uniq_text_listing_lines(paths).map { |p| { "path" => p, "kind" => "filename" } }
      apply_sort_results_to_match_records(records, sort_results)
    end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
    # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: Content query active → content hit records; else filename-only records; sort_results and absolute_paths handled in collectors ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
    def search_matches_for_structured_output(effective_root, filename_query, content_query, **kwargs)
      if content_query_active?(content_query)
        collect_content_match_hit_records(effective_root, filename_query, content_query, **kwargs)
      else
        collect_filename_only_match_records(effective_root, filename_query, content_query, **kwargs)
      end
    end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: search_summary.effective_search_root — same string as attach_summary_search_root / DISPLAY_PATH (.to_s) ([REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]); matches via search_matches_for_structured_output ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
    def build_json_search_document(effective_root, filename_query, content_query, **kwargs)
      {
        "search_summary" => {
          "effective_search_root" => effective_root.to_s
        },
        "matches" => search_matches_for_structured_output(effective_root, filename_query, content_query, **kwargs)
      }
    end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # How: FORMAT_JSON_SEARCH_OUTPUT — coerce Hash/String leaves to UTF-8 for JSON.generate (paths may be ASCII-8BIT with UTF-8 bytes); ascii_only false preserves Unicode in output ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
    def format_json_search_output(effective_root, filename_query, content_query, **kwargs)
      doc = build_json_search_document(effective_root, filename_query, content_query, **kwargs)
      JSON.generate(json_document_string_tree_utf8(doc), ascii_only: false)
    end

    # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: search_summary includes effective_search_root and applied_filters (queries + match_logic); matches via search_matches_for_structured_output ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]).
    def build_yaml_search_document(effective_root, filename_query, content_query, **kwargs)
      ml = kwargs.fetch(:match_logic, :and)
      {
        "search_summary" => {
          "effective_search_root" => effective_root.to_s,
          "applied_filters" => {
            "filename_query" => filename_query.to_s,
            "content_query" => content_query.to_s,
            "match_logic" => ml.to_s
          }
        },
        "matches" => search_matches_for_structured_output(effective_root, filename_query, content_query, **kwargs)
      }
    end

    # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
    # How: YAML.dump on build_yaml_search_document — valid YAML including zero matches ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
    def format_yaml_search_output(effective_root, filename_query, content_query, **kwargs)
      YAML.dump(build_yaml_search_document(effective_root, filename_query, content_query, **kwargs))
    end

    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    def build_json_directory_search_document(effective_root, directory_query, **kwargs)
      {
        "search_summary" => {
          "effective_search_root" => effective_root.to_s
        },
        "matches" => collect_directory_only_match_records(effective_root, directory_query, **kwargs)
      }
    end

    def format_json_directory_search_output(effective_root, directory_query, **kwargs)
      doc = build_json_directory_search_document(effective_root, directory_query, **kwargs)
      JSON.generate(json_document_string_tree_utf8(doc), ascii_only: false)
    end

    def build_yaml_directory_search_document(effective_root, directory_query, **kwargs)
      {
        "search_summary" => {
          "effective_search_root" => effective_root.to_s,
          "applied_filters" => {
            "directory_query" => directory_query.to_s
          }
        },
        "matches" => collect_directory_only_match_records(effective_root, directory_query, **kwargs)
      }
    end

    def format_yaml_directory_search_output(effective_root, directory_query, **kwargs)
      YAML.dump(build_yaml_directory_search_document(effective_root, directory_query, **kwargs))
    end

    # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # How: Caller merges into run_summary after a successful search; omits unset optional sections; warning_count only if > 0 ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]). output_options may record sort_results, absolute_paths, output_mode, count_only (true only) for active text/structured modes ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]). permission_behavior :silent_skip — never emit warning_count (no reporting of skipped paths [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
    # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — after SearchRoot.each_matching_path_after_validating_queries, pass the same filename_query, content_query, match_logic, and matcher option hashes; match_count must equal collected path count ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
    def build_session_summary_content(effective_root, filename_query, content_query, match_count:, warning_count: nil,
                                       directory_query: "", **kwargs)
      kw = kwargs.dup
      sort_results = kw.delete(:sort_results)
      absolute_paths = kw.delete(:absolute_paths)
      output_mode = kw.delete(:output_mode)
      count_only = kw.delete(:count_only)

      exclude_dir_names = kw[:exclude_dir_names]
      exclude_dir_relative_paths = kw[:exclude_dir_relative_paths]
      exclude_dir_relative_path_regexes = kw[:exclude_dir_relative_path_regexes]
      after_time = kw[:after_time]
      before_time = kw[:before_time]
      time_field = kw[:time_field]
      min_depth = kw[:min_depth]
      max_depth = kw[:max_depth]
      include_extensions = kw[:include_extensions]
      exclude_extensions = kw[:exclude_extensions]
      include_hidden = kw.fetch(:include_hidden, false)
      follow_symlinks = kw.fetch(:follow_symlinks, false)
      filename_match_options = kw[:filename_match_options] || {}
      content_match_options = kw[:content_match_options] || {}
      match_logic = kw.fetch(:match_logic, :and)
      max_results = kw[:max_results]
      permission_behavior = kw.fetch(:permission_behavior, :fail_fast)
      unreadable_skipped = kw[:unreadable_skipped]
      git_scope = kw[:git_scope]
      commit_ref = kw[:commit_ref]
      commit_range = kw[:commit_range]
      include_deleted = kw[:include_deleted]
      include_renamed = kw[:include_renamed]
      history_content_source = kw[:history_content_source]

      perm = validate_permission_behavior!(permission_behavior)
      warns = if perm == :silent_skip
                0
              elsif warning_count.nil?
                Array(unreadable_skipped).size
              else
                Integer(warning_count)
              end

      out = {
        "effective_search_root" => effective_root.to_s,
        "queries" => {
          "filename_query" => filename_query.to_s,
          "content_query" => content_query.to_s,
          "directory_query" => directory_query.to_s,
          "filename_query_active" => name_query_active?(filename_query),
          "content_query_active" => content_query_active?(content_query),
          "directory_query_active" => directory_query_active?(directory_query),
          "match_logic" => match_logic.to_s
        },
        "result_count" => Integer(match_count)
      }

      fmo = session_summary_serialize_options_map(filename_match_options)
      out["filename_match_options"] = fmo unless fmo.empty?

      cmo = session_summary_serialize_options_map(content_match_options)
      out["content_match_options"] = cmo unless cmo.empty?

      exclusions = {}
      if exclude_dir_names.is_a?(Array) && !exclude_dir_names.empty?
        exclusions["exclude_dir_names"] = exclude_dir_names.map(&:to_s)
      end
      if exclude_dir_relative_paths.is_a?(Array) && !exclude_dir_relative_paths.empty?
        exclusions["exclude_dir_relative_paths"] = exclude_dir_relative_paths.map(&:to_s)
      end
      if exclude_dir_relative_path_regexes.is_a?(Array) && !exclude_dir_relative_path_regexes.empty?
        exclusions["exclude_dir_relative_path_regexes"] =
          exclude_dir_relative_path_regexes.map { |re| re.is_a?(Regexp) ? re.source : re.to_s }
      end
      out["exclusions"] = exclusions unless exclusions.empty?

      if after_time || before_time || time_field
        tb = {}
        tb["after"] = after_time.to_s if after_time
        tb["before"] = before_time.to_s if before_time
        tb["field"] = time_field.to_s if time_field
        out["time_bounds"] = tb
      end

      path_filters = {}
      path_filters["min_depth"] = min_depth unless min_depth.nil?
      path_filters["max_depth"] = max_depth unless max_depth.nil?
      if include_extensions.is_a?(Array) && !include_extensions.empty?
        path_filters["include_extensions"] = include_extensions.map(&:to_s)
      end
      if exclude_extensions.is_a?(Array) && !exclude_extensions.empty?
        path_filters["exclude_extensions"] = exclude_extensions.map(&:to_s)
      end
      path_filters["include_hidden"] = true if include_hidden
      path_filters["follow_symlinks"] = true if follow_symlinks
      out["path_filters"] = path_filters unless path_filters.empty?

      out["max_results"] = max_results unless max_results.nil?

      out["permission_behavior"] = perm.to_s if perm != :fail_fast

      # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
      # [PROC-IMPL_CODE_TEST_SYNC] [PROC-LEAP]
      # How: Step 13 git map — stripped string fields share session_summary_git_assign_stripped! (S09.REFACTOR); history_content_source still gated when falsy ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
      unless git_scope.nil?
        git = { "scope" => git_scope.to_s }
        session_summary_git_assign_stripped!(git, "commit_ref", commit_ref)
        session_summary_git_assign_stripped!(git, "commit_range", commit_range)
        git["include_deleted"] = include_deleted unless include_deleted.nil?
        git["include_renamed"] = include_renamed unless include_renamed.nil?
        session_summary_git_assign_stripped!(git, "history_content_source", history_content_source) if history_content_source
        out["git"] = git
      end

      oo = {}
      oo["sort_results"] = sort_results.to_s unless sort_results.nil?
      oo["absolute_paths"] = true if absolute_paths == true
      oo["output_mode"] = output_mode.to_s if output_mode
      oo["count_only"] = true if count_only == true
      out["output_options"] = oo unless oo.empty?

      out["warning_count"] = warns if warns.positive?

      out
    end

    # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
    # [PROC-IMPL_CODE_TEST_SYNC] [PROC-LEAP]
    # How: BUILD_SESSION_SUMMARY_CONTENT step 13 — set git[string_key] only when raw.to_s.strip is non-empty (commit_ref, commit_range, history_content_source when caller passes truthy raw; S09.REFACTOR).
    def session_summary_git_assign_stripped!(git, string_key, raw)
      s = raw.to_s.strip
      git[string_key] = s unless s.empty?
    end
    private :session_summary_git_assign_stripped!

    # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
    # How: SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP — opts must be nil or a Hash (Map CONTRACT); non-Hash raises TypeError; string keys via transform_keys; values via transform_values (Symbol→string; booleans; Regexp→source; else pass-through) ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
    def session_summary_serialize_options_map(opts)
      return {} if opts.nil?
      raise TypeError, "options map must be a Hash or nil" unless opts.is_a?(Hash)
      return {} if opts.empty?

      opts.transform_keys(&:to_s).transform_values do |v|
        case v
        when Symbol then v.to_s
        when true, false then v
        when Regexp then v.source
        else v
        end
      end
    end

    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: Sub-step of FORMAT_UNREADABLE_FILE_WARNINGS — coerce to array, strip each path, omit blanks, sort lexicographically (pure; no I/O).
    def normalized_unreadable_warning_paths(paths)
      Array(paths).filter_map do |p|
        s = p.to_s.strip
        s unless s.empty?
      end.sort
    end
    private :normalized_unreadable_warning_paths

    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: FORMAT_UNREADABLE_FILE_WARNINGS — nil when normalized list empty; else one warning line ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] no-warning boundary).
    def format_unreadable_file_warnings(paths)
      arr = normalized_unreadable_warning_paths(paths)
      return nil if arr.empty?

      n = arr.size
      noun = n == 1 ? "file" : "files"
      "Warning: skipped #{n} unreadable #{noun}: #{arr.join(", ")}"
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
    # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: When count_only, text output is only the match count line — listing_lines ignored ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]); when false, join listing_lines (path-per-line for filename-only [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]; path:line:text for content hits [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]). Optional unreadable_skipped — when non-empty, append FORMAT_UNREADABLE_FILE_WARNINGS line ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] session summary warning_count uses same path list via build_session_summary_content).
    # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
    # How: text_color — when false, no ANSI in returned string; when true, decoration may apply in text mode only (structured output never uses this path [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]).
    def format_text_search_output(count_only:, match_count:, listing_lines: nil, unreadable_skipped: nil, text_color: false)
      base = if count_only
               format_count_only_match_line(match_count)
             else
               Array(listing_lines).join("\n")
             end
      w = format_unreadable_file_warnings(unreadable_skipped)
      return base if w.nil?

      base.empty? ? w : "#{base}\n#{w}"
    end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # How: Deep-copy tree for JSON.generate — only String leaves normalized so the json gem does not warn on BINARY-encoded UTF-8 path bytes ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
    def json_document_string_tree_utf8(value)
      case value
      when Hash
        value.transform_values { |v| json_document_string_tree_utf8(v) }
      when Array
        value.map { |e| json_document_string_tree_utf8(e) }
      when String
        json_scalar_utf8_for_generate(value)
      else
        value
      end
    end

    # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
    # How: Match FilenameTextMatch-style handling — force UTF-8 when binary holds valid UTF-8; scrub or transcode otherwise ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
    def json_scalar_utf8_for_generate(s)
      str = s.to_s
      if str.encoding == Encoding::UTF_8
        return str if str.valid_encoding?

        return str.scrub
      end
      d = str.dup
      if d.encoding == Encoding::ASCII_8BIT
        d.force_encoding(Encoding::UTF_8)
        return d if d.valid_encoding?

        return str.encode(Encoding::UTF_8, invalid: :replace, undef: :replace)
      end

      str.encode(Encoding::UTF_8, invalid: :replace, undef: :replace)
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
    # How: Integer(match_count) then "#{n} #{noun}" with noun = match|matches (FORMAT_TEXT_SEARCH_OUTPUT count_only branch; same grammar as format_unreadable_file_warnings).
    def format_count_only_match_line(match_count)
      n = Integer(match_count)
      noun = n == 1 ? "match" : "matches"
      "#{n} #{noun}"
    end
    private :json_document_string_tree_utf8, :json_scalar_utf8_for_generate, :format_count_only_match_line
  end
end
