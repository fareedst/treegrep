# frozen_string_literal: true

require_relative "content_text_match"

module Treegrep
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  module SearchRun
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: VALIDATE_SEARCH_RUN_QUERIES — typed failure when both queries inactive ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
    class EmptySearchQueriesError < StandardError; end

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

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: VALIDATE_SEARCH_RUN_QUERIES — both inactive → EmptySearchQueriesError before traverse.
    def validate_search_run_queries!(filename_query, content_query)
      return if name_query_active?(filename_query) || content_query_active?(content_query)

      raise EmptySearchQueriesError,
            "File-name and content queries cannot both be empty or whitespace-only"
    end
  end
end
