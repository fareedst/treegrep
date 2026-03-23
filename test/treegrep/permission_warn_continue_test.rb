# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"
require_relative "../../lib/treegrep/content_text_match"

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
class PermissionWarnContinueTest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir("treegrep_perm_warn_")
  end

  def teardown
    FileUtils.remove_entry(@dir) if @dir && File.directory?(@dir)
  end

  def unix_chmod_unreadable?
    !Gem.win_platform?
  end

  def chmod_makes_file_unreadable?(path)
    File.chmod(0o000, path)
    File.size(path)
    false
  rescue Errno::EACCES, Errno::EPERM
    true
  ensure
    File.chmod(0o644, path) if File.exist?(path)
  end

  # [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: Example [45] — permission_behavior :fail aborts when secret is unreadable. Basenames ordered so secret is traversed before the readable match (Dir.children sort) so no prior yield occurs.
  def test_permission_fail_raises_when_secret_encountered_REQ_TREEGREP_PERMISSION_FAIL_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    good = File.join(@dir, "zzz_good.txt")
    secret = File.join(@dir, "secret.txt")
    File.write(good, "hello world\n")
    File.write(secret, "hello secret\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(secret)

    File.chmod(0o000, secret)
    seen = []
    assert_raises(Errno::EACCES, Errno::EPERM) do
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        @dir, "", "hello",
        permission_behavior: :fail
      ) { |p| seen << p }
    end
    assert_empty seen
  ensure
    File.chmod(0o644, secret) if secret && File.exist?(secret)
  end

  # [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # How: After at least one yield, first unreadable content read still aborts (no further yields).
  def test_permission_fail_stops_after_first_unreadable_after_a_yield_REQ_TREEGREP_PERMISSION_FAIL_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    good = File.join(@dir, "aaa_good.txt")
    secret = File.join(@dir, "z_secret.txt")
    File.write(good, "hello world\n")
    File.write(secret, "hello secret\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(secret)

    File.chmod(0o000, secret)
    seen = []
    assert_raises(Errno::EACCES, Errno::EPERM) do
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        @dir, "", "hello",
        permission_behavior: :fail
      ) { |p| seen << p }
    end
    assert_equal [good], seen
  ensure
    File.chmod(0o644, secret) if secret && File.exist?(secret)
  end

  # [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: Boundary — no unreadable files; strict :fail completes and returns matches.
  def test_permission_fail_only_readable_succeeds_REQ_TREEGREP_PERMISSION_FAIL_TEXT_MATCH
    good = File.join(@dir, "good.txt")
    File.write(good, "hello world\n")
    paths = []
    Treegrep::SearchRoot.each_matching_path_after_validating_queries(
      @dir, "", "hello",
      permission_behavior: :fail
    ) { |p| paths << p }

    assert_equal [good], paths
  end

  # [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # How: :fail normalizes to :fail_fast for internal consistency.
  def test_normalize_permission_behavior_fail_to_fail_fast_REQ_TREEGREP_PERMISSION_FAIL_TEXT_MATCH
    assert_equal :fail_fast, Treegrep::SearchRun.normalize_permission_behavior(:fail)
    assert_equal :fail_fast, Treegrep::SearchRun.validate_permission_behavior!(:fail)
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: Default :fail_fast — EACCES from content read propagates.
  def test_fail_fast_raises_on_unreadable_content_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    good = File.join(@dir, "good.txt")
    secret = File.join(@dir, "secret.txt")
    File.write(good, "hello world\n")
    File.write(secret, "secret body\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(secret)

    File.chmod(0o000, secret)
    assert_raises(Errno::EACCES, Errno::EPERM) do
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        @dir, "", "hello",
        permission_behavior: :fail_fast
      ) { |_| nil }
    end
  ensure
    File.chmod(0o644, secret) if secret && File.exist?(secret)
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: Example 1 — matches from readable file; unreadable path collected and warning text names it.
  def test_warn_and_continue_yields_good_and_collects_secret_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    good = File.join(@dir, "good.txt")
    secret = File.join(@dir, "secret.txt")
    File.write(good, "hello world\n")
    File.write(secret, "secret body\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(secret)

    File.chmod(0o000, secret)
    skipped = []
    paths = []
    Treegrep::SearchRoot.each_matching_path_after_validating_queries(
      @dir, "", "hello",
      permission_behavior: :warn_and_continue,
      unreadable_skipped: skipped
    ) { |p| paths << p }

    assert_equal [good], paths
    assert_equal [secret], skipped
    warn_line = Treegrep::SearchRun.format_unreadable_file_warnings(skipped)
    refute_nil warn_line
    assert_match(/skip/i, warn_line)
    assert_includes warn_line, "secret.txt"
  ensure
    File.chmod(0o644, secret) if secret && File.exist?(secret)
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # How: FORMAT_TEXT_SEARCH_OUTPUT — optional unreadable_skipped appends one warning line after listing ([REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] composition).
  def test_format_text_search_output_appends_unreadable_warning_after_listing_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    listing = ["/tmp/good.txt:1:hello"]
    skipped = ["/tmp/secret.txt"]
    out = Treegrep::SearchRun.format_text_search_output(
      count_only: false,
      match_count: 0,
      listing_lines: listing,
      unreadable_skipped: skipped
    )
    assert_includes out, "/tmp/good.txt:1:hello"
    assert_match(/Warning:.*secret\.txt/i, out)
    assert_operator out, :include?, "\n"
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # How: count_only true still appends unreadable warning when paths were skipped (warning aggregates with match count line).
  def test_format_text_search_output_count_only_appends_unreadable_warning_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    out = Treegrep::SearchRun.format_text_search_output(
      count_only: true,
      match_count: 1,
      unreadable_skipped: ["/x/secret.txt"]
    )
    assert_includes out, "1 match"
    assert_match(/Warning:.*secret\.txt/i, out)
    assert_operator out, :include?, "\n"
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: Empty unreadable_skipped does not add a trailing line to FORMAT_TEXT_SEARCH_OUTPUT.
  def test_format_text_search_output_ignores_empty_unreadable_skipped_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    out = Treegrep::SearchRun.format_text_search_output(
      count_only: true,
      match_count: 2,
      unreadable_skipped: []
    )
    assert_equal "2 matches", out
  end

  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: FORMAT_UNREADABLE_FILE_WARNINGS — after normalizing entries, no usable path strings remain → OUTPUT absent (nil), same effect as empty list (no user-facing warning line).
  def test_format_unreadable_file_warnings_absent_when_all_paths_blank_after_strip_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    assert_nil Treegrep::SearchRun.format_unreadable_file_warnings(["  ", "\t", ""])
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: Boundary — no unreadable files → format_unreadable_file_warnings is nil.
  def test_no_unreadable_no_warning_line_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    good = File.join(@dir, "good.txt")
    File.write(good, "hello world\n")
    skipped = []
    Treegrep::SearchRoot.each_matching_path_after_validating_queries(
      @dir, "", "hello",
      permission_behavior: :warn_and_continue,
      unreadable_skipped: skipped
    ) { |_| nil }

    assert_empty skipped
    assert_nil Treegrep::SearchRun.format_unreadable_file_warnings(skipped)
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: validate_permission_behavior! rejects unknown symbols; lists supported values including silent_skip.
  def test_invalid_permission_behavior_raises_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidPermissionBehaviorError) do
      Treegrep::SearchRun.validate_permission_behavior!(:retry_forever)
    end
    assert_match(/permission_behavior/i, err.message)
    assert_match(/silent_skip/, err.message)
    assert_operator err.message, :include?, ":fail,"
  end

  # [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: :silent_skip is a valid normalized permission behavior.
  def test_validate_permission_behavior_accepts_silent_skip_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    assert_equal :silent_skip, Treegrep::SearchRun.validate_permission_behavior!(:silent_skip)
  end

  # [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: ContentTextMatch returns :unreadable under warn policy.
  def test_matches_in_file_unreadable_symbol_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    path = File.join(@dir, "x.txt")
    File.write(path, "abc\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(path)

    File.chmod(0o000, path)
    assert_equal :unreadable,
                 Treegrep::ContentTextMatch.matches_in_file(path, "abc", permission_behavior: :warn_and_continue)
  ensure
    File.chmod(0o644, path) if path && File.exist?(path)
  end

  # [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: Example 1 — unreadable secret does not stop run and is not reported (no warning path, format nil).
  def test_silent_skip_completes_without_reporting_secret_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    good = File.join(@dir, "good.txt")
    secret = File.join(@dir, "secret.txt")
    File.write(good, "hello world\n")
    File.write(secret, "secret body\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(secret)

    File.chmod(0o000, secret)
    skipped = []
    paths = []
    Treegrep::SearchRoot.each_matching_path_after_validating_queries(
      @dir, "", "hello",
      permission_behavior: :silent_skip,
      unreadable_skipped: skipped
    ) { |p| paths << p }

    assert_equal [good], paths
    assert_empty skipped
    assert_nil Treegrep::SearchRun.format_unreadable_file_warnings(skipped)
  ensure
    File.chmod(0o644, secret) if secret && File.exist?(secret)
  end

  # [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: Unreadable file does not match content even if it would contain the needle.
  def test_silent_skip_unreadable_file_not_a_match_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    secret = File.join(@dir, "secret.txt")
    File.write(secret, "unique_needle_xyz\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(secret)

    File.chmod(0o000, secret)
    paths = []
    Treegrep::SearchRoot.each_matching_path_after_validating_queries(
      @dir, "", "unique_needle_xyz",
      permission_behavior: :silent_skip
    ) { |p| paths << p }

    assert_empty paths
  ensure
    File.chmod(0o644, secret) if secret && File.exist?(secret)
  end

  # [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: ContentTextMatch returns :unreadable for silent_skip same as warn (caller decides recording).
  def test_matches_in_file_silent_skip_unreadable_symbol_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" unless unix_chmod_unreadable?

    path = File.join(@dir, "x.txt")
    File.write(path, "abc\n")
    skip "chmod 0 did not make file unreadable (e.g. root)" unless chmod_makes_file_unreadable?(path)

    File.chmod(0o000, path)
    assert_equal :unreadable,
                 Treegrep::ContentTextMatch.matches_in_file(path, "abc", permission_behavior: :silent_skip)
  ensure
    File.chmod(0o644, path) if path && File.exist?(path)
  end

end
