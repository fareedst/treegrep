# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
class SessionSummaryContentTest < Minitest::Test
  # --- Group: BUILD_SESSION_SUMMARY_CONTENT git block (step 13) ---
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [PROC-IMPL_CODE_TEST_SYNC] [PROC-LEAP]
  # How: Step 13 — IF history_content_source SET STRING after strip; blank-after-strip must not emit a key (same hygiene as commit_ref / commit_range; essence_pseudocode step 13; Phase F three-way alignment S09.SYNC).
  def test_summary_git_omits_history_content_source_when_whitespace_only_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 0,
        git_scope: :tracked,
        history_content_source: "   \t  ",
        filename_match_options: { regex: false, smart_case: false }
      )
      refute sum["git"].key?("history_content_source"),
             "OUTPUT git map must omit history_content_source when blank after strip (essence_pseudocode step 13; CONTRACT git)"
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: Example 1 — root, content query, exclude_dirs, git tracked, result count ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  def test_summary_reports_root_queries_exclusions_git_and_count_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      system("git", "init", tmpdir, out: File::NULL, err: File::NULL)
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "app.rb", "needle",
        match_count: 4,
        exclude_dir_names: %w[vendor],
        git_scope: :tracked,
        match_logic: :or,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      )
      assert_equal effective.to_s, sum["effective_search_root"]
      assert_equal "app.rb", sum["queries"]["filename_query"]
      assert_equal "needle", sum["queries"]["content_query"]
      assert sum["queries"]["filename_query_active"]
      assert sum["queries"]["content_query_active"]
      assert_equal "or", sum["queries"]["match_logic"]
      assert_equal %w[vendor], sum["exclusions"]["exclude_dir_names"]
      assert_equal "tracked", sum["git"]["scope"]
      assert_equal 4, sum["result_count"]
      refute sum.key?("warning_count")
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: Unset optional sections omitted ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  def test_summary_omits_unset_optional_sections_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "x", "",
        match_count: 0,
        filename_match_options: { regex: false, smart_case: false }
      )
      refute sum.key?("exclusions")
      refute sum.key?("time_bounds")
      refute sum.key?("path_filters")
      refute sum.key?("git")
      refute sum.key?("warning_count")
      refute sum.key?("max_results")
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  def test_summary_warning_count_when_warnings_present_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 1,
        warning_count: 2,
        filename_match_options: { regex: false, smart_case: false }
      )
      assert_equal 2, sum["warning_count"]
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  def test_summary_warning_count_from_unreadable_skipped_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 0,
        unreadable_skipped: ["/tmp/a", "/tmp/b"],
        filename_match_options: { regex: false, smart_case: false }
      )
      assert_equal 2, sum["warning_count"]
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  def test_summary_path_filters_and_time_bounds_when_set_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "z", "",
        match_count: 0,
        min_depth: 1,
        max_depth: 5,
        include_extensions: %w[.rb .js],
        exclude_extensions: [".log"],
        after_time: "2020-01-01",
        time_field: :modified,
        filename_match_options: { regex: false, smart_case: false }
      )
      assert_equal 1, sum["path_filters"]["min_depth"]
      assert_equal 5, sum["path_filters"]["max_depth"]
      assert_equal %w[.rb .js], sum["path_filters"]["include_extensions"]
      assert_equal [".log"], sum["path_filters"]["exclude_extensions"]
      assert_equal "2020-01-01", sum["time_bounds"]["after"]
      assert_equal "modified", sum["time_bounds"]["field"]
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: silent_skip — summary must not report warning_count even if unreadable_skipped is mistakenly populated ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
  def test_summary_silent_skip_omits_warning_count_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "x",
        match_count: 1,
        permission_behavior: :silent_skip,
        unreadable_skipped: ["/tmp/should_not_report"],
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      )
      assert_equal "silent_skip", sum["permission_behavior"]
      refute sum.key?("warning_count")
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: Step 3 failure path — invalid permission_behavior raises InvalidPermissionBehaviorError ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  def test_summary_invalid_permission_behavior_raises_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      assert_raises(Treegrep::SearchRun::InvalidPermissionBehaviorError) do
        Treegrep::SearchRun.build_session_summary_content(
          effective, "a", "",
          match_count: 0,
          permission_behavior: :not_a_real_policy,
          filename_match_options: { regex: false, smart_case: false }
        )
      end
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: Step 4 failure path — non-Integer-coercible warning_count propagates ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  def test_summary_non_integer_warning_count_raises_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      assert_raises(ArgumentError) do
        Treegrep::SearchRun.build_session_summary_content(
          effective, "a", "",
          match_count: 0,
          warning_count: "nope",
          filename_match_options: { regex: false, smart_case: false }
        )
      end
    end
  end

  # --- Group: SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP (FUNCTION in IMPL essence_pseudocode) ---
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: INPUT is a Map (Hash) or nil per CONTRACT; non-Map opts must not be treated as an empty Map — callers must get TypeError, not silent {} ([PROC-IMPL_CODE_TEST_SYNC] S09.RED).
  def test_SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP_raises_type_error_when_opts_not_hash_or_nil_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    assert_raises(TypeError) do
      Treegrep::SearchRun.session_summary_serialize_options_map("")
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP — Regexp values in matcher option maps must become JSON/YAML-safe strings (Regexp#source) in OUTPUT ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  # Group: BUILD_SESSION_SUMMARY_CONTENT step 6–7 → SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP; asserts effect on summary Hash OUTPUT.
  def test_summary_filename_match_options_regexp_value_serializes_to_source_string_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 0,
        filename_match_options: { regex: true, pattern: /needle/ }
      )
      assert_equal "needle", sum["filename_match_options"]["pattern"],
                   "OUTPUT must be string-keyed JSON-friendly map; Regexp must not leak into merged run_summary"
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_COUNT_ONLY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # How: Text output modes — count_only recorded when true ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] aligns with FORMAT_TEXT_SEARCH_OUTPUT).
  def test_summary_output_options_sort_absolute_output_mode_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 0,
        sort_results: :path,
        absolute_paths: true,
        output_mode: :json,
        filename_match_options: { regex: false, smart_case: false }
      )
      assert_equal "path", sum["output_options"]["sort_results"]
      assert_equal true, sum["output_options"]["absolute_paths"]
      assert_equal "json", sum["output_options"]["output_mode"]
    end
  end

  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_COUNT_ONLY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  def test_summary_output_options_count_only_true_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 3,
        count_only: true,
        filename_match_options: { regex: false, smart_case: false }
      )
      assert_equal true, sum["output_options"]["count_only"]
    end
  end
end
