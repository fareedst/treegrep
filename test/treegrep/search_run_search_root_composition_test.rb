# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# Composition binding: SearchRoot.traverse_for_search_after_validating_queries → SearchRun.validate_search_run_queries! → traverse_for_search
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
class SearchRunSearchRootValidateTraverseCompositionTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Trigger validated traverse after EFFECTIVE_SEARCH_ROOT + ATTACH; both queries inactive → validate raises EmptySearchQueriesError;
  # TRAVERSE_FOR_SEARCH callback must not run (Find.find not reached for match_callback; Phase G, no UI).
  def test_validated_traverse_both_queries_inactive_raises_before_callback_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "orphan.txt"), "body")
      run_summary = {}
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)

      collected = []
      yielded = false
      assert_raises(Treegrep::SearchRun::EmptySearchQueriesError) do
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, "", "") do |path|
          yielded = true
          collected << path
        end
      end
      refute yielded, "callback must not run when validate aborts before traverse"
      assert_empty collected
      assert_equal process_cwd.to_s, run_summary["effective_search_root"]
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Name query active, content inactive — validate no-op; traverse yields files (same binding, success path).
  def test_validated_traverse_name_only_active_invokes_callback_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "alpha.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, "alpha", "") do |path|
        collected << path if path.end_with?("alpha.txt")
      end
      assert_equal 1, collected.size, "expected traverse callback after successful validate"
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Content query active, file-name inactive — validate passes; traversal runs for downstream content match (Phase G).
  def test_validated_traverse_content_only_active_invokes_callback_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "data.txt"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, "", "needle") do |path|
        collected << path if path.end_with?("data.txt")
      end
      assert_equal 1, collected.size
    end
  end
end
