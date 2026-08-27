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

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  # How: invert_match without active name query → InvalidSearchRunOptionError (content-only run).
  def test_validate_invert_match_without_name_query_raises_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
      Treegrep::SearchRun.validate_search_run_queries!("", "needle", filename_match_options: { invert_match: true })
    end
    assert_match(/invert_match/i, err.message)
    assert_match(/filename_match_options/, err.message)
    assert_match(/file-name query/i, err.message)
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  # How: Empty both queries still EmptySearchQueriesError before invert check.
  def test_validate_both_empty_invert_still_empty_queries_error_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    assert_raises(Treegrep::SearchRun::EmptySearchQueriesError) do
      Treegrep::SearchRun.validate_search_run_queries!("", "", filename_match_options: { invert_match: true })
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  def test_validate_invert_match_ok_when_name_active_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    Treegrep::SearchRun.validate_search_run_queries!(".rb", "", filename_match_options: { invert_match: true })
    Treegrep::SearchRun.validate_search_run_queries!(".rb", "x", filename_match_options: { invert_match: true })
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  def test_validate_content_invert_without_content_query_raises_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
      Treegrep::SearchRun.validate_search_run_queries!("x", "", content_match_options: { invert_match: true })
    end
    assert_match(/invert_match/i, err.message)
    assert_match(/content query/i, err.message)
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  def test_validate_content_invert_ok_when_content_active_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Treegrep::SearchRun.validate_search_run_queries!("", "tok", content_match_options: { invert_match: true })
    Treegrep::SearchRun.validate_search_run_queries!("a", "tok", content_match_options: { invert_match: true })
  end
end

# Block: VALIDATE_GIT_SCOPE
# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
# [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
class SearchRunValidateGitScopeTest < Minitest::Test
  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_nil_all_tracked_REQ_TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
    assert_nil Treegrep::SearchRun.validate_git_scope!(nil)
    assert_nil Treegrep::SearchRun.validate_git_scope!(:all)
    assert_equal :tracked, Treegrep::SearchRun.validate_git_scope!(:tracked)
  end

  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_untracked_REQ_TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
    assert_equal :untracked, Treegrep::SearchRun.validate_git_scope!(:untracked)
  end

  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_staged_REQ_TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH
    assert_equal :staged, Treegrep::SearchRun.validate_git_scope!(:staged)
  end

  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_modified_unstaged_REQ_TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
    assert_equal :modified_unstaged, Treegrep::SearchRun.validate_git_scope!(:modified_unstaged)
  end

  # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_staged_and_modified_REQ_TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH
    assert_equal :staged_and_modified, Treegrep::SearchRun.validate_git_scope!(:staged_and_modified)
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_specific_commit_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    assert_equal :specific_commit, Treegrep::SearchRun.validate_git_scope!(:specific_commit, commit_ref: "abc123")
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_specific_commit_missing_commit_ref_raises_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    assert_raises(Treegrep::SearchRun::MissingGitCommitRefError) do
      Treegrep::SearchRun.validate_git_scope!(:specific_commit)
    end
    assert_raises(Treegrep::SearchRun::MissingGitCommitRefError) do
      Treegrep::SearchRun.validate_git_scope!(:specific_commit, commit_ref: "")
    end
    assert_raises(Treegrep::SearchRun::MissingGitCommitRefError) do
      Treegrep::SearchRun.validate_git_scope!(:specific_commit, commit_ref: "   \t")
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_commit_range_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    assert_equal :commit_range, Treegrep::SearchRun.validate_git_scope!(:commit_range, commit_range: "main..feature")
  end

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_commit_range_missing_commit_range_raises_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    assert_raises(Treegrep::SearchRun::MissingGitCommitRangeError) do
      Treegrep::SearchRun.validate_git_scope!(:commit_range)
    end
    assert_raises(Treegrep::SearchRun::MissingGitCommitRangeError) do
      Treegrep::SearchRun.validate_git_scope!(:commit_range, commit_range: "")
    end
    assert_raises(Treegrep::SearchRun::MissingGitCommitRangeError) do
      Treegrep::SearchRun.validate_git_scope!(:commit_range, commit_range: "   \t")
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_BASED_SCOPE_PATH_AND_CONTENT_ELIGIBILITY] [ARCH-TREEGREP_GIT_COMMIT_BASED_SCOPE_PATH_AND_CONTENT_ELIGIBILITY] [REQ-TREEGREP_GIT_COMMIT_BASED_SCOPE_PATH_AND_CONTENT_ELIGIBILITY]
  # How: Aggregate slice — specific_commit and commit_range validators both belong to commit-based scope eligibility (prompt-53).
  def test_commit_based_scope_aggregate_specific_commit_and_commit_range_REQ_TREEGREP_GIT_COMMIT_BASED_SCOPE_PATH_AND_CONTENT_ELIGIBILITY
    assert_equal :specific_commit, Treegrep::SearchRun.validate_git_scope!(:specific_commit, commit_ref: "abc123")
    assert_equal :commit_range, Treegrep::SearchRun.validate_git_scope!(:commit_range, commit_range: "main..feature")
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  def test_validate_include_deleted_nil_false_true_REQ_TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
    assert_equal false, Treegrep::SearchRun.validate_include_deleted!(nil)
    assert_equal false, Treegrep::SearchRun.validate_include_deleted!(false)
    assert_equal true, Treegrep::SearchRun.validate_include_deleted!(true)
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  def test_validate_include_deleted_invalid_raises_REQ_TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
      Treegrep::SearchRun.validate_include_deleted!(:not_a_boolean)
    end
    assert_match(/include_deleted/i, err.message)
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  def test_validate_include_renamed_nil_true_false_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
    assert_equal true, Treegrep::SearchRun.validate_include_renamed!(nil)
    assert_equal true, Treegrep::SearchRun.validate_include_renamed!(true)
    assert_equal false, Treegrep::SearchRun.validate_include_renamed!(false)
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  def test_validate_include_renamed_invalid_raises_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
      Treegrep::SearchRun.validate_include_renamed!(:not_a_boolean)
    end
    assert_match(/include_renamed/i, err.message)
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  def test_validate_history_content_source_nil_and_working_tree_only_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    gs = :specific_commit
    assert_equal :working_tree_only, Treegrep::SearchRun.validate_history_content_source!(nil, git_scope: gs)
    assert_equal :working_tree_only, Treegrep::SearchRun.validate_history_content_source!(:working_tree_only, git_scope: gs)
    assert_equal :working_tree_only, Treegrep::SearchRun.validate_history_content_source!(nil, git_scope: :commit_range)
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  # How: VALIDATE_HISTORY_CONTENT_SOURCE — :commit_snapshot with :specific_commit returns :commit_snapshot ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]).
  def test_validate_history_content_source_commit_snapshot_only_with_specific_commit_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
    assert_equal :commit_snapshot,
                 Treegrep::SearchRun.validate_history_content_source!(:commit_snapshot, git_scope: :specific_commit)
    # [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
    # How: VALIDATE_HISTORY_CONTENT_SOURCE — :commit_snapshot with :commit_range raises UnsupportedSearchRunOptionError ([REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]).
    err = assert_raises(Treegrep::SearchRun::UnsupportedSearchRunOptionError) do
      Treegrep::SearchRun.validate_history_content_source!(:commit_snapshot, git_scope: :commit_range)
    end
    assert_match(/commit_snapshot/i, err.message)
    assert_match(/commit_range/i, err.message)
  end

  # Procedure: VALIDATE_HISTORY_CONTENT_SOURCE — :commit_snapshot branch when git_scope is not :specific_commit or :commit_range
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
  # How: OUTPUT/effect — RAISE InvalidSearchRunOptionError; message requires :specific_commit and reports actual git_scope ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]); contrast :commit_range path uses UnsupportedSearchRunOptionError ([REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]).
  def test_validate_history_content_source_commit_snapshot_rejects_non_commit_scopes_VALIDATE_HISTORY_CONTENT_SOURCE_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
    %i[tracked untracked staged modified_unstaged staged_and_modified all].each { |gs| assert_history_commit_snapshot_rejects_non_commit_git_scope!(gs) }
    assert_history_commit_snapshot_rejects_non_commit_git_scope!(nil)
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  def test_validate_history_content_source_invalid_raises_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
      Treegrep::SearchRun.validate_history_content_source!(:historical_blob, git_scope: :specific_commit)
    end
    assert_match(/history_content_source/i, err.message)
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_validate_git_scope_invalid_raises_REQ_TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidGitScopeError) do
      Treegrep::SearchRun.validate_git_scope!(:not_a_supported_git_scope)
    end
    assert_match(/git_scope/i, err.message)
    assert_match(/untracked/i, err.message)
    assert_match(/staged/i, err.message)
    assert_match(/modified_unstaged/i, err.message)
    assert_match(/staged_and_modified/i, err.message)
    assert_match(/specific_commit/i, err.message)
    assert_match(/commit_range/i, err.message)
  end

  private

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
  # How: DRY helper — VALIDATE_HISTORY_CONTENT_SOURCE other :commit_snapshot git_scope → InvalidSearchRunOptionError (contrast :commit_range → UnsupportedSearchRunOptionError).
  def assert_history_commit_snapshot_rejects_non_commit_git_scope!(git_scope)
    err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
      Treegrep::SearchRun.validate_history_content_source!(:commit_snapshot, git_scope: git_scope)
    end
    label = "git_scope=#{git_scope.inspect}"
    assert_match(/specific_commit/i, err.message, label)
    assert_match(/commit_snapshot/i, err.message, label)
    assert_match(git_scope.inspect, err.message, label)
  end
end
