# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../../lib/treegrep/usage_help"
require_relative "../../lib/treegrep/cli"

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
# Phase G composition ([PROC-IMPL_CODE_TEST_SYNC]): bin → Treegrep::CLI.run; help prints CLI.help_text (embeds concise_usage_text + flag reference).
class UsageHelpBinCompositionTest < Minitest::Test
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  def treegrep_bin_or_skip
    path = File.expand_path("../../bin/treegrep", __dir__)
    skip "bin/treegrep missing" unless File.file?(path)
    path
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # How: --help → exit 0; stdout embeds UsageHelp.concise_usage_text and CLI flag reference.
  def test_bin_help_stdout_equals_concise_usage_text_phase_g
    bin = treegrep_bin_or_skip
    expected = Treegrep::UsageHelp.concise_usage_text

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} --help 2>&1`.dup.force_encoding(Encoding::UTF_8)
        assert_equal 0, $?.exitstatus, out
        assert_includes out, expected
        assert_includes out, "CLI usage"
        assert_equal Treegrep::CLI.help_text, out
      end
    end
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # How: -h → same as Treegrep::CLI.help_text.
  def test_bin_short_h_stdout_equals_concise_usage_text_phase_g
    bin = treegrep_bin_or_skip

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} -h 2>&1`.dup.force_encoding(Encoding::UTF_8)
        assert_equal 0, $?.exitstatus, out
        assert_equal Treegrep::CLI.help_text, out
      end
    end
  end
end
