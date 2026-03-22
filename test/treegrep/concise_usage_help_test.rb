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
end

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
class ConciseUsageHelpBinTest < Minitest::Test
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: --help exits 0 and prints summary; does not run search ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
  def test_bin_help_flag_prints_usage_and_exits_zero_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    bin = File.expand_path("../../bin/treegrep", __dir__)
    skip "bin/treegrep missing" unless File.file?(bin)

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
  def test_bin_short_h_prints_usage_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
    bin = File.expand_path("../../bin/treegrep", __dir__)
    skip "bin/treegrep missing" unless File.file?(bin)

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} -h 2>&1`
        assert_equal 0, $?.exitstatus, out
        assert_includes out.downcase, "content"
      end
    end
  end
end
