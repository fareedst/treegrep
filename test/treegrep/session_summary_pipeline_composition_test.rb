# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"
require_relative "../../lib/treegrep/search_match"

# Phase G composition: SearchRoot pipeline → SearchRun.build_session_summary_content (no UI).
class SessionSummaryPipelineCompositionTest < Minitest::Test
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — validate+traverse+match collects paths; summary with same queries/kwargs reports aligned query flags, result_count, serialized filename_match_options ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  def test_pipeline_name_only_then_summary_aligns_flags_count_and_options_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "alpha.txt"), "body without the name substring in content")
      File.write(File.join(tmpdir, "beta.txt"), "alpha word appears here but wrong basename")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }

      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "alpha", "",
        filename_match_options: fn_opts,
        content_match_options: {}
      ) { |p| paths << p }

      assert_equal 1, paths.size
      assert paths.first.end_with?("alpha.txt")

      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "alpha", "",
        match_count: paths.size,
        filename_match_options: fn_opts,
        content_match_options: {}
      )

      assert_equal effective.to_s, sum["effective_search_root"]
      assert_equal "alpha", sum["queries"]["filename_query"]
      assert_equal "", sum["queries"]["content_query"]
      assert_equal true, sum["queries"]["filename_query_active"]
      assert_equal false, sum["queries"]["content_query_active"]
      assert_equal paths.size, sum["result_count"]
      assert_equal fn_opts.transform_keys(&:to_s), sum["filename_match_options"]
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — dual-query pipeline respects match_logic; summary match_logic string and result_count stay consistent with collected paths ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
  def test_pipeline_dual_query_match_logic_forwarded_into_summary_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }

      Treegrep::SearchMatch.supported_match_logics.each do |logic|
        paths = []
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, ".rb", "token",
          match_logic: logic,
          filename_match_options: fn_opts,
          content_match_options: co_opts
        ) { |p| paths << p }

        sum = Treegrep::SearchRun.build_session_summary_content(
          effective, ".rb", "token",
          match_count: paths.size,
          match_logic: logic,
          filename_match_options: fn_opts,
          content_match_options: co_opts
        )

        assert_equal logic.to_s, sum["queries"]["match_logic"], "summary must echo pipeline match_logic #{logic.inspect}"
        assert_equal true, sum["queries"]["filename_query_active"]
        assert_equal true, sum["queries"]["content_query_active"]
        case logic
        when :and
          assert_equal 1, paths.size
          assert_equal 1, sum["result_count"]
        when :or
          assert_equal 2, paths.size
          assert_equal 2, sum["result_count"]
        else
          flunk "unexpected match_logic #{logic.inspect}"
        end
      end
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — validate+traverse+match forwards exclude_dir_relative_path_regexes into traverse (regex prune); summary with identical kwargs reports exclusions and result_count consistent with collected paths ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]).
  def test_pipeline_exclude_dir_relative_path_regexes_align_paths_and_summary_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      nested_skip = File.join(tmpdir, "skip", "nested")
      Dir.mkdir(File.join(tmpdir, "skip"))
      Dir.mkdir(nested_skip)
      Dir.mkdir(File.join(tmpdir, "keep"))
      File.write(File.join(nested_skip, "a.txt"), "needle")
      File.write(File.join(tmpdir, "keep", "b.txt"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      patterns = ["^skip/"]

      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "needle",
        exclude_dir_relative_path_regexes: patterns,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      ) { |p| paths << p }

      assert_equal 1, paths.size
      assert paths.first.end_with?("keep/b.txt"), "only keep/ subtree should yield; ^skip/ prunes skip/nested (rel must include / after prefix)"

      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "", "needle",
        match_count: paths.size,
        exclude_dir_relative_path_regexes: patterns,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      )

      assert_equal patterns, sum["exclusions"]["exclude_dir_relative_path_regexes"]
      assert_equal paths.size, sum["result_count"]
      assert_equal "needle", sum["queries"]["content_query"]
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — each_matching_path_after_validating_queries forwards include_extensions into traverse; build_session_summary_content with the same kwargs lists path_filters.include_extensions consistent with collected paths (Phase G; no UI).
  def test_pipeline_include_extensions_align_paths_and_summary_path_filters_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "needle")
      File.write(File.join(tmpdir, "app.py"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      inc = %w[.rb]

      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "needle",
        include_extensions: inc,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      ) { |p| paths << p }

      assert_equal 1, paths.size
      assert paths.first.end_with?("app.rb")

      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "", "needle",
        match_count: paths.size,
        include_extensions: inc,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      )

      assert_equal inc.map(&:to_s), sum["path_filters"]["include_extensions"]
      assert_equal paths.size, sum["result_count"]
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — each_matching_path_after_validating_queries forwards exclude_extensions into traverse; build_session_summary_content with the same kwargs lists path_filters.exclude_extensions consistent with collected paths (Phase G; no UI).
  def test_pipeline_exclude_extensions_align_paths_and_summary_path_filters_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "needle")
      File.write(File.join(tmpdir, "app.py"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      excl = %w[.py]

      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "needle",
        exclude_extensions: excl,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      ) { |p| paths << p }

      assert_equal 1, paths.size
      assert paths.first.end_with?("app.rb")

      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "", "needle",
        match_count: paths.size,
        exclude_extensions: excl,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      )

      assert_equal excl.map(&:to_s), sum["path_filters"]["exclude_extensions"]
      assert_equal paths.size, sum["result_count"]
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # [PROC-IMPL_CODE_TEST_SYNC]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY — each_matching_path_after_validating_queries with git_scope :tracked then build_session_summary_content with aligned kwargs; forwarded history_content_source that is whitespace-only must not appear in summary git map (BUILD_SESSION_SUMMARY_CONTENT step 13; no UI).
  def test_pipeline_git_tracked_whitespace_history_content_source_omitted_in_summary_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      system("git", "init", tmpdir, out: File::NULL, err: File::NULL)
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "tracked.rb"), "needle")
      system("git", "-C", tmpdir, "add", "tracked.rb", out: File::NULL, err: File::NULL)
      system("git", "-C", tmpdir, "-c", "user.email=t@e", "-c", "user.name=T", "commit", "-m", "m",
             out: File::NULL, err: File::NULL)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      fn_opts = { regex: false, smart_case: false }
      co_opts = { regex: false, smart_case: false }
      hcs = "   \t  "

      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "needle",
        git_scope: :tracked,
        history_content_source: hcs,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      ) { |p| paths << p }

      assert_equal 1, paths.size
      assert paths.first.end_with?("tracked.rb")

      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "", "needle",
        match_count: paths.size,
        git_scope: :tracked,
        history_content_source: hcs,
        filename_match_options: fn_opts,
        content_match_options: co_opts
      )

      assert_equal "tracked", sum["git"]["scope"]
      refute sum["git"].key?("history_content_source"),
             "Phase G: summary git map must omit blank-after-strip history_content_source when kwargs match pipeline"
      assert_equal paths.size, sum["result_count"]
    end
  end
end
