# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../../lib/treegrep/usage_help"

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# Phase G composition ([PROC-IMPL_CODE_TEST_SYNC]): entry-point wiring only — no UI.
# BINDING: bin/treegrep BIN_MAIN → require "treegrep/usage_help" → Treegrep::UsageHelp.help_requested?(ARGV);
#          on help, print Treegrep::UsageHelp.concise_usage_text (matches essence_pseudocode Composition ORDER).
class UsageHelpBinCompositionTest < Minitest::Test
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  def treegrep_bin_or_skip
    path = File.expand_path("../../bin/treegrep", __dir__)
    skip "bin/treegrep missing" unless File.file?(path)
    path
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: Phase G — trigger bin with --help → stdout must equal UsageHelp.concise_usage_text (delegation effect; no SearchRoot/SearchRun).
  def test_bin_help_stdout_equals_concise_usage_text_phase_g
    bin = treegrep_bin_or_skip
    expected = Treegrep::UsageHelp.concise_usage_text

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} --help 2>&1`
        assert_equal 0, $?.exitstatus, out
        assert_equal expected, out
      end
    end
  end

  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: Phase G — trigger bin with -h → same stdout as concise_usage_text (HELP_REQUESTED? true branch).
  def test_bin_short_h_stdout_equals_concise_usage_text_phase_g
    bin = treegrep_bin_or_skip
    expected = Treegrep::UsageHelp.concise_usage_text

    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        out = `ruby #{bin} -h 2>&1`
        assert_equal 0, $?.exitstatus, out
        assert_equal expected, out
      end
    end
  end
end
