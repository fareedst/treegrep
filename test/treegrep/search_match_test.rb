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
  # How: REQ [19] example 1 — app.rb and notes.txt both contain token; name '.rb' + content 'token' + match_logic :and → only app.rb.
  def test_and_logic_returns_app_rb_not_notes_txt_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, ".rb", "token") do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, ".rb", "token",
          match_logic: :and,
          filename_match_options: fn_opts,
          content_match_options: co_opts
        )
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("app.rb")
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # How: REQ [19] boundary — name query matches, content does not → excluded under :and.
  def test_and_excludes_file_matching_name_only_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "app.rb")
      File.write(path, "no matching phrase in body")
      refute Treegrep::SearchMatch.path_matches_search_run?(
        path, ".rb", "token",
        match_logic: :and,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      )
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # How: REQ [19] boundary — content matches, file-name query does not → excluded under :and.
  def test_and_excludes_file_matching_content_only_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "notes.txt")
      File.write(path, "token")
      refute Treegrep::SearchMatch.path_matches_search_run?(
        path, ".rb", "token",
        match_logic: :and,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      )
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: REQ [20] example 1 — app.rb has no matching content, notes.txt has token; name '.rb' + content 'token' + match_logic :or → both files.
  def test_or_logic_returns_app_rb_and_notes_txt_REQ_TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "no matching phrase in body")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, ".rb", "token") do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, ".rb", "token",
          match_logic: :or,
          filename_match_options: fn_opts,
          content_match_options: co_opts
        )
      end
      assert_equal 2, paths.size
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[app.rb notes.txt], basenames
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: REQ [20] boundary — file matches both name and content; traversal yields that path once (no duplicate entries; weighted scoring out of scope).
  def test_or_file_matching_both_queries_appears_once_REQ_TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, ".rb", "token") do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, ".rb", "token",
          match_logic: :or,
          filename_match_options: fn_opts,
          content_match_options: co_opts
        )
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
      assert Treegrep::SearchMatch.path_matches_search_run?(
        path, "app", "",
        match_logic: :or,
        filename_match_options: { regex: false, smart_case: false }
      )
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  # How: Name-only + invert — eligible basenames are those that do not contain .rb.
  def test_traverse_invert_rb_yields_notes_not_app_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "x")
      File.write(File.join(tmpdir, "notes.txt"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false, invert_match: true }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", filename_match_options: { invert_match: true }
      ) do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, ".rb", "",
          filename_match_options: fn_opts
        )
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("notes.txt")
    end
  end

  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  # How: OR + invert name — notes.txt passes inverted name gate; app.rb fails inverted name but passes on content "token".
  def test_or_invert_name_plus_content_finds_notes_and_app_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false, invert_match: true }
      co_opts = { regex: false, smart_case: false }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "token", filename_match_options: { invert_match: true }
      ) do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, ".rb", "token",
          match_logic: :or,
          filename_match_options: fn_opts,
          content_match_options: co_opts
        )
      end
      assert_equal 2, paths.size
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[app.rb notes.txt], basenames
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # How: REQ [38] example 1 — content "token" + invert → b.txt eligible, a.txt not.
  def test_traverse_content_invert_yields_b_not_a_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      co_opts = { regex: false, smart_case: false, invert_match: true }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, "", "token", content_match_options: { invert_match: true }
      ) do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, "", "token",
          content_match_options: co_opts
        )
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("b.txt")
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  # How: Binary-skipped path returns nil hits — not treated as non-matching text under invert.
  def test_content_invert_excludes_default_binary_skipped_file_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "good.txt"), "no match phrase\n")
      path_bin = File.join(tmpdir, "blob.png")
      File.binwrite(path_bin, "prefix\0junk\ntoken\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      co_opts = { regex: false, smart_case: false, invert_match: true }
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, "", "token", content_match_options: { invert_match: true }
      ) do |path|
        paths << path if Treegrep::SearchMatch.path_matches_search_run?(
          path, "", "token",
          content_match_options: co_opts
        )
      end
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[good.txt], basenames
    end
  end

  # --- Test group: CONTENT_PATH_PASSES_CONTENT_GATE (IMPL essence FUNCTION) ---
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # How: Validates public singleton visibility for Treegrep::SearchMatch.content_path_passes_content_gate? — aligns with CONTENT_PATH_PASSES_CONTENT_GATE essence (nil → false; invert_match flips empty vs non-empty) ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).
  def test_content_path_passes_content_gate_is_public_on_search_match_singleton_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    assert Treegrep::SearchMatch.singleton_class.public_method_defined?(:content_path_passes_content_gate?),
           "CONTENT_PATH_PASSES_CONTENT_GATE should be publicly callable for OUTPUT contract tests ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH])"
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  def test_working_tree_only_content_false_for_missing_path_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    missing = "/no/such/file_#{Process.pid}_#{Time.now.to_i}"
    refute Treegrep::SearchMatch.path_matches_search_run?(
      missing, "", "needle",
      content_match_options: { regex: false, smart_case: false },
      history_content_source: :working_tree_only
    )
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  def test_working_tree_only_content_true_when_file_exists_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "needle\n")
      assert Treegrep::SearchMatch.path_matches_search_run?(
        path, "", "needle",
        content_match_options: { regex: false, smart_case: false },
        history_content_source: :working_tree_only
      )
    end
  end
end
