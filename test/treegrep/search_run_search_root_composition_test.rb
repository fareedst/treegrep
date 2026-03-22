# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# Composition bindings (Phase G [PROC-IMPL_CODE_TEST_SYNC]):
# - traverse_for_search_after_validating_queries → SearchRun.validate_search_run_queries! → traverse_for_search (VALIDATED_TRAVERSE_THIN_WRAPPER)
# - traverse_for_search → SearchRun.validate_permission_behavior! at entry (TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE)
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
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

  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE — traverse_for_search forwards caller permission_behavior into SearchRun.validate_permission_behavior! before Find; assert delegation (no UI).
  def test_traverse_for_search_delegates_permission_behavior_to_search_run_validate_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      seen = []
      orig = Treegrep::SearchRun.method(:validate_permission_behavior!)
      Treegrep::SearchRun.define_singleton_method(:validate_permission_behavior!) do |pb|
        seen << pb
        orig.call(pb)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search(effective, permission_behavior: :silent_skip) { |_| }
      ensure
        Treegrep::SearchRun.define_singleton_method(:validate_permission_behavior!, orig)
      end
      assert_equal [:silent_skip], seen
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — after validate_search_run_queries!, traverse_for_search receives the same after_time, before_time, time_field, permission_behavior, unreadable_skipped the caller passed (Phase G trigger → unit called → kwargs → traverse).
  def test_validated_traverse_forwards_time_and_permission_kwargs_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "needle.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      after = Time.utc(2024, 6, 1, 12, 0, 0)
      before = Time.utc(2025, 1, 1, 0, 0, 0)
      skipped = []
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.dup
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "needle", "",
          after_time: after,
          before_time: before,
          time_field: :modified,
          permission_behavior: :warn_and_continue,
          unreadable_skipped: skipped
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal after, captured[:after_time]
      assert_equal before, captured[:before_time]
      assert_equal :modified, captured[:time_field]
      assert_equal :warn_and_continue, captured[:permission_behavior]
      assert_same skipped, captured[:unreadable_skipped]
    end
  end
end
