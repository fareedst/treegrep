# frozen_string_literal: true

require_relative "search_run"
require_relative "filename_text_match"
require_relative "content_text_match"

module Treegrep
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: Run-level per-path decision for name and/or content queries after validate_search_run_queries!; composes filename and content matchers.
  module SearchMatch
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: Raised when both queries are active and match_logic is neither :and nor :or.
    class UnsupportedMatchLogicError < StandardError; end

    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: Single frozen list for PATH_MATCHES_SEARCH_RUN dual-query CONTROL and supported_match_logics (no duplicate symbol literals).
    SUPPORTED_MATCH_LOGICS = %i[and or].freeze

    module_function

    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: FUNCTION SUPPORTED_MATCH_LOGIC_VALUES — exposes SUPPORTED_MATCH_LOGICS for callers and tests.
    def supported_match_logics
      SUPPORTED_MATCH_LOGICS
    end

    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # How: PATH_MATCHES_SEARCH_RUN — at least one query active; when both active, match_logic :and (intersection) or :or (union); single-query modes ignore match_logic; filename_match_options may include invert_match ([REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]); content_match_options may include invert_match ([REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]) and whole_word (text mode); matches_in_file returns nil when invert_match and scan suppressed (binary/byte cap). Content gate: nil → not eligible; else invert flips empty vs non-empty hits. Paths with no regular file on disk yield empty content hits ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]). When history_content_source is :working_tree_only (commit-based runs), content matching does not run without a regular file on disk ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). When :commit_snapshot, content uses git cat-file at commit_snapshot_ref ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]). permission_behavior :warn_and_continue — matches_in_file may return :unreadable; path appended to unreadable_skipped when array provided ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]). :silent_skip — same :unreadable handling but paths are not recorded ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
    # OR short-circuits on file-name match to skip content reads; AND requires name then content when both active.
    def path_matches_search_run?(path, filename_query, content_query, match_logic: :and, filename_match_options: {}, content_match_options: {},
                                 permission_behavior: :fail_fast, unreadable_skipped: nil, history_content_source: nil,
                                 commit_snapshot_ref: nil, content_git_anchor_root: nil)
      name_on = SearchRun.name_query_active?(filename_query)
      content_on = SearchRun.content_query_active?(content_query)

      unless name_on || content_on
        raise ArgumentError,
              "filename_query and content_query cannot both be inactive; use SearchRun.validate_search_run_queries! before traversal"
      end

      both_active = name_on && content_on
      if both_active && !SUPPORTED_MATCH_LOGICS.include?(match_logic)
        raise UnsupportedMatchLogicError,
              "match_logic must be :and or :or when both queries are active (got #{match_logic.inspect})"
      end

      # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
      # How: Dual-query OR — true if basename matches or content gate passes (including invert_match); name match skips line reads.
      if both_active && match_logic == :or
        return true if name_on && FilenameTextMatch.keep_path?(path, filename_query, **filename_match_options)
        if content_on
          hits = content_hits_for_path(path, content_query, content_match_options, permission_behavior,
                                       history_content_source: history_content_source,
                                       commit_snapshot_ref: commit_snapshot_ref,
                                       content_git_anchor_root: content_git_anchor_root)
          return false if record_unreadable_skip_and_false!(hits, path, unreadable_skipped, permission_behavior)

          return true if content_path_passes_content_gate?(hits, content_match_options)
        end
        return false
      end

      # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] — AND / single-query name gate
      if name_on && !FilenameTextMatch.keep_path?(path, filename_query, **filename_match_options)
        return false
      end

      # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] — AND / single-query content gate
      if content_on
        hits = content_hits_for_path(path, content_query, content_match_options, permission_behavior,
                                     history_content_source: history_content_source,
                                     commit_snapshot_ref: commit_snapshot_ref,
                                     content_git_anchor_root: content_git_anchor_root)
        return false if record_unreadable_skip_and_false!(hits, path, unreadable_skipped, permission_behavior)

        return false unless content_path_passes_content_gate?(hits, content_match_options)
      end

      true
    end

    class << self
      # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
      # How: Exposes raw content hits (Array of line_number/line hashes, :unreadable, or nil) for text listing; same transport as PATH_MATCHES_SEARCH_RUN content branch ([REQ-TREEGREP_CONTENT_TEXT_MATCH]).
      def content_hits_for_search_run_path(path, content_query, content_match_options, permission_behavior,
                                           history_content_source: nil, commit_snapshot_ref: nil, content_git_anchor_root: nil)
        content_hits_for_path(path, content_query, content_match_options, permission_behavior,
                              history_content_source: history_content_source,
                              commit_snapshot_ref: commit_snapshot_ref,
                              content_git_anchor_root: content_git_anchor_root)
      end

      # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
      # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
      # How: COMPOSITION_CONTENT_HITS_AND_GATE — call content_hits_for_search_run_path then content_path_passes_content_gate? with the same arguments as PATH_MATCHES_SEARCH_RUN content branch ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).

      # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
      # How: Ruby implementation of FUNCTION CONTENT_PATH_PASSES_CONTENT_GATE — public singleton Treegrep::SearchMatch.content_path_passes_content_gate?; same :and / :or gate; nil → false; invert → empty passes; else non-empty ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).
      def content_path_passes_content_gate?(hits, content_match_options)
        return false if hits.nil?

        inv = !!(content_match_options || {})[:invert_match]
        inv ? hits.empty? : !hits.empty?
      end

      private

      # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
      # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
      # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
      # How: Strip permission_behavior from content_match_options so PATH_MATCHES_SEARCH_RUN controls policy ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]). When history_content_source is :working_tree_only, skip matches_in_file unless File.file? so absent paths never content-match ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). When :commit_snapshot, SearchRoot.git_file_blob_at_commit! then ContentTextMatch.matches_in_blob ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]).
      def content_hits_for_path(path, content_query, content_match_options, permission_behavior,
                               history_content_source: nil, commit_snapshot_ref: nil, content_git_anchor_root: nil)
        if history_content_source == :working_tree_only && !File.file?(path.to_s)
          return []
        end

        co = (content_match_options || {}).dup
        co.delete(:permission_behavior)
        if history_content_source == :commit_snapshot
          root = content_git_anchor_root
          ref = commit_snapshot_ref
          if root.nil? || ref.nil? || ref.to_s.strip.empty?
            return []
          end

          require_relative "search_root" unless defined?(Treegrep::SearchRoot)
          blob = Treegrep::SearchRoot.git_file_blob_at_commit!(root, ref, path)
          return [] if blob.nil?

          return ContentTextMatch.matches_in_blob(blob, content_query, **co, permission_behavior: permission_behavior)
        end

        ContentTextMatch.matches_in_file(path, content_query, **co, permission_behavior: permission_behavior)
      end

      # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
      # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
      # How: When hits is :unreadable, append path only for :warn_and_continue with a collector; return true so caller treats as non-match ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] no reporting).
      def record_unreadable_skip_and_false!(hits, path, unreadable_skipped, permission_behavior)
        return false unless hits == :unreadable

        unreadable_skipped << path if unreadable_skipped && permission_behavior == :warn_and_continue
        true
      end
    end
  end
end
