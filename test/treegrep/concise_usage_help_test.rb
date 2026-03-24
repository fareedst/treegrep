# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../../lib/treegrep/usage_help"

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
class ConciseUsageHelpTest < Minitest::Test
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: Example 1 — name, content, time, exclude dirs, Git scope ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
  def test_concise_usage_mentions_main_queries_and_filters_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    text = Treegrep::UsageHelp.concise_usage_text
    assert_includes text.downcase, "file name"
    assert_includes text.downcase, "content"
    assert_includes text.downcase, "time"
    assert_includes text.downcase, "exclud"
    assert_includes text.downcase, "git"
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: HELP_REQUESTED?(argv) — true for --help or -h in argv; false otherwise (maps to FUNCTION HELP_REQUESTED? in essence_pseudocode).
  def test_help_requested_predicate_matches_pseudocode_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    assert Treegrep::UsageHelp.help_requested?(%w[--help]), "expected --help in argv to request help"
    assert Treegrep::UsageHelp.help_requested?(%w[-h]), "expected -h in argv to request help"
    refute Treegrep::UsageHelp.help_requested?([]), "expected empty argv not to request help"
    refute Treegrep::UsageHelp.help_requested?(%w[search-pattern]), "expected non-help argv not to request help"
  end
end

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
class ConciseUsageHelpBinTest < Minitest::Test
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: Resolve bin/treegrep path for subprocess tests ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
  def treegrep_bin_or_skip
    path = File.expand_path("../../bin/treegrep", __dir__)
    skip "bin/treegrep missing" unless File.file?(path)
    path
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: --help exits 0 and prints summary; does not run search ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
  def test_bin_help_flag_prints_usage_and_exits_zero_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    bin = treegrep_bin_or_skip

    Dir.mktmpdir do |tmpdir|
      # Boundary: no .git — help still works
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} --help 2>&1`
        assert_equal 0, $?.exitstatus, out
        t = out.downcase
        assert_includes t, "file name"
        assert_includes t, "content"
        assert_includes t, "time"
        assert_includes t, "exclud"
        assert_includes t, "git"
      end
    end
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: -h exits 0 and prints summary fragment ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
  def test_bin_short_h_prints_usage_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    bin = treegrep_bin_or_skip

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} -h 2>&1`
        assert_equal 0, $?.exitstatus, out
        assert_includes out.downcase, "content"
      end
    end
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: BIN_MAIN ELSE — non-help argv exits 1; stderr hints --help/-h (PROCEDURE BIN_MAIN in essence_pseudocode).
  def test_bin_non_help_exits_one_with_stderr_hint_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    bin = treegrep_bin_or_skip

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} some-arg 2>&1`
        assert_equal 1, $?.exitstatus, out
        assert_match(/--help|-h/, out.downcase)
      end
    end
  end
end
