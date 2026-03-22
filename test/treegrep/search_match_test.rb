# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_match"
require_relative "../../lib/treegrep/search_root"

# [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
class SearchMatchTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # How: Guard — matches validate_search_run_queries! contract; inactive both queries is invalid input for this API.
  def test_both_queries_inactive_raises_argument_error_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    err = assert_raises(ArgumentError) do
      Treegrep::SearchMatch.path_matches_search_run?("/tmp/x", "", "")
    end
    assert_match(/inactive/i, err.message)
  end

  # --- Test group: SUPPORTED_MATCH_LOGIC_VALUES + DATA SUPPORTED_MATCH_LOGICS ---
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: OUTPUT equals Treegrep::SearchMatch::SUPPORTED_MATCH_LOGICS via supported_match_logics; same list as PATH_MATCHES_SEARCH_RUN include? guard (essence_pseudocode).
  def test_supported_match_logics_returns_and_or_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    assert_equal Treegrep::SearchMatch::SUPPORTED_MATCH_LOGICS, Treegrep::SearchMatch.supported_match_logics
    assert_equal %i[and or], Treegrep::SearchMatch.supported_match_logics
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: Unknown match_logic when both active → UnsupportedMatchLogicError.
  def test_both_active_match_logic_xor_raises_unsupported_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.rb")
      File.write(path, "token")
      assert_raises(Treegrep::SearchMatch::UnsupportedMatchLogicError) do
        Treegrep::SearchMatch.path_matches_search_run?(path, ".rb", "token", match_logic: :xor)
      end
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # How: Prompt Example 1 — app.rb with token and notes.txt with token; name .rb and content token with :and → only app.rb.
  def test_and_logic_returns_app_rb_not_notes_txt_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, ".rb", "token") do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(path, ".rb", "token", match_logic: :and)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("app.rb")
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # How: Boundary — matches name only, not content → excluded under :and.
  def test_and_excludes_file_matching_name_only_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "app.rb")
      File.write(path, "no matching phrase in body")
      refute Treegrep::SearchMatch.path_matches_search_run?(path, ".rb", "token", match_logic: :and)
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # How: Boundary — matches content only, not file-name → excluded under :and.
  def test_and_excludes_file_matching_content_only_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "notes.txt")
      File.write(path, "token")
      refute Treegrep::SearchMatch.path_matches_search_run?(path, ".rb", "token", match_logic: :and)
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: Prompt [20] Example 1 — app.rb no token in body, notes.txt has token; .rb OR token → both paths.
  def test_or_logic_returns_app_rb_and_notes_txt_REQ_TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "no matching phrase in body")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, ".rb", "token") do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(path, ".rb", "token", match_logic: :or)
      end
      assert_equal 2, paths.size
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[app.rb notes.txt], basenames
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: Boundary — file satisfies both name and content appears once per traversal (no duplicate rows).
  def test_or_file_matching_both_queries_appears_once_REQ_TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, ".rb", "token") do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(path, ".rb", "token", match_logic: :or)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("app.rb")
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Single active query — match_logic :or does not raise (ignored when only one query is active).
  def test_name_only_with_match_logic_or_does_not_raise_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "app.rb")
      File.write(path, "x")
      assert Treegrep::SearchMatch.path_matches_search_run?(path, "app", "", match_logic: :or)
    end
  end
end
