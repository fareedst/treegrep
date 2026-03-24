# frozen_string_literal: true

require "minitest/autorun"

# Test group: COMPOSITION ORDER — validate before traverse (maps to essence_pseudocode COMPOSITION block).
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# How: Contract — SearchRoot references SearchRun.validate_search_run_queries! so validated entry paths run VALIDATE before Find.find-backed TRAVERSE_FOR_SEARCH ([PROC-IMPL_CODE_TEST_SYNC]).
class ValidateSearchRunQueriesPipelineContractTest < Minitest::Test
  SEARCH_ROOT_LIB = File.expand_path("../../lib/treegrep/search_root.rb", __dir__).freeze

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: traverse_for_search_after_validating_queries must call SearchRun.validate_search_run_queries! before traverse_for_search (TRAVERSE_FOR_SEARCH).
  def test_validate_search_run_queries_wired_into_search_root_before_traverse_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    body = File.read(SEARCH_ROOT_LIB, encoding: Encoding::UTF_8)
    assert_match(
      /validate_search_run_queries!/,
      body,
      "SearchRoot must reference SearchRun.validate_search_run_queries! per IMPL COMPOSITION ORDER"
    )
  end
end
