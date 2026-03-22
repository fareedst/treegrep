# frozen_string_literal: true

require_relative "search_run"
require_relative "filename_text_match"
require_relative "content_text_match"

module Treegrep
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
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
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: PATH_MATCHES_SEARCH_RUN — at least one query active; when both active, match_logic :and (intersection) or :or (union); single-query modes ignore match_logic.
    # OR short-circuits on file-name match to skip content reads; AND requires name then content when both active.
    def path_matches_search_run?(path, filename_query, content_query, match_logic: :and, filename_match_options: {}, content_match_options: {})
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
      # How: Dual-query OR — true if basename matches or content hits; name match skips line reads.
      if both_active && match_logic == :or
        return true if name_on && FilenameTextMatch.keep_path?(path, filename_query, **filename_match_options)
        if content_on
          hits = ContentTextMatch.matches_in_file(path, content_query, **content_match_options)
          return true unless hits.empty?
        end
        return false
      end

      # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] — AND / single-query name gate
      if name_on && !FilenameTextMatch.keep_path?(path, filename_query, **filename_match_options)
        return false
      end

      # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] — AND / single-query content gate
      if content_on
        hits = ContentTextMatch.matches_in_file(path, content_query, **content_match_options)
        return false if hits.empty?
      end

      true
    end
  end
end
