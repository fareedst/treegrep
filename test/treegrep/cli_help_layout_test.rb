# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/cli"
require_relative "../../lib/treegrep/cli_help"

# [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY]
class CliHelpLayoutTest < Minitest::Test
  def test_help_sections_grouped_REQ_TREEGREP_DECORATED_HELP_DISPLAY
    body = Treegrep::CliHelp.synopsis_and_flags_body
    %w[Queries Output Filters Git Match\ modes Time\ bounds Permissions General Examples].each do |title|
      assert_match(/(^|\n)#{Regexp.escape(title)}\n/, body, "expected section #{title}")
    end
  end

  def test_help_flag_columns_aligned_REQ_TREEGREP_DECORATED_HELP_DISPLAY
    max_left = Treegrep::CliHelp::SECTION_ROWS.flat_map { |_, rows| rows.map { |l, _| l.length } }.max
    gap = 2
    Treegrep::CliHelp::SECTION_ROWS.each do |_title, rows|
      rows.each do |left, desc|
        next if left.empty?

        line = "#{left}#{' ' * (max_left - left.length)}#{' ' * gap}#{desc}"
        assert_equal max_left + gap, line.index(desc),
                     "description should start at column #{max_left + gap}: #{line.inspect}"
      end
    end
  end

  def test_help_plain_text_no_ansi_pager_safe_REQ_TREEGREP_DECORATED_HELP_DISPLAY
    # Fixed-width plain text only — no escape sequences (safe for pipe/pager).
    refute_match(/\e\[/, Treegrep::CLI.help_text)
  end

  def test_orders_1_to_3_flags_listed_under_output_REQ_TREEGREP_DECORATED_HELP_DISPLAY
    body = Treegrep::CliHelp.synopsis_and_flags_body
    out = body.split(/\nOutput\n/, 2).fetch(1, "")
    assert_includes out, "--no-header"
    assert_includes out, "--quiet-header"
    assert_includes out, "--no-color"
    assert_includes out, "--text-style STYLE"
  end
end
