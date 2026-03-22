# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_run"
require_relative "../../lib/treegrep/content_text_match"

# Block: NAME_QUERY_ACTIVE (FUNCTION NAME_QUERY_ACTIVE)
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
class SearchRunNameQueryActiveTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: OUTPUT false when strip-empty — same boundary as FILE_NAME_TEXT_KEEP no-op ([REQ-TREEGREP_FILENAME_TEXT_MATCH]).
  def test_name_query_active_false_for_empty_and_whitespace_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    refute Treegrep::SearchRun.name_query_active?("")
    refute Treegrep::SearchRun.name_query_active?("   \t")
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: OUTPUT true when non-empty after strip.
  def test_name_query_active_true_when_non_empty_after_strip_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    assert Treegrep::SearchRun.name_query_active?("report")
    assert Treegrep::SearchRun.name_query_active?("  report  ")
  end
end

# Block: CONTENT_QUERY_ACTIVE (FUNCTION CONTENT_QUERY_ACTIVE)
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
class SearchRunContentQueryActiveTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Same boolean as ContentTextMatch.content_filter_active? per essence (single definition).
  def test_content_query_active_matches_content_filter_active_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    ["", " ", "\t", "body", "  x  "].each do |q|
      assert_equal(
        Treegrep::ContentTextMatch.content_filter_active?(q),
        Treegrep::SearchRun.content_query_active?(q),
        "expected SearchRun.content_query_active?(#{q.inspect}) to match ContentTextMatch.content_filter_active?"
      )
    end
  end
end

# Block: VALIDATE_SEARCH_RUN_QUERIES (PROCEDURE VALIDATE_SEARCH_RUN_QUERIES)
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
class SearchRunValidateSearchRunQueriesTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: OUTPUT/effect — RAISE EmptySearchQueriesError when NAME_QUERY_ACTIVE and CONTENT_QUERY_ACTIVE both false.
  def test_validate_raises_when_both_queries_inactive_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::EmptySearchQueriesError) do
      Treegrep::SearchRun.validate_search_run_queries!("", "")
    end
    assert_match(/cannot both be empty/i, err.message)
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: No raise when name query active (content inactive).
  def test_validate_no_raise_when_only_name_active_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Treegrep::SearchRun.validate_search_run_queries!("x", "")
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: No raise when content query active (name inactive).
  def test_validate_no_raise_when_only_content_active_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Treegrep::SearchRun.validate_search_run_queries!("", "needle")
  end
end
