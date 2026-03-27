# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/cli"

# [IMPL-TREEGREP_CLI] [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
# Phase G — composition: no UI; validates bindings between CLI OptionParser and ByteSizeParse, and kwargs pipeline.
class CliByteSizeParseCompositionTest < Minitest::Test
  # [IMPL-TREEGREP_CLI] [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: OptionParser --max-content-file-bytes / --max-content-size must assign the same Integer as Treegrep::ByteSizeParse.parse_cap for the same string (lib/treegrep/cli.rb handler → parse_cap).
  def test_cli_max_content_flag_value_matches_parse_cap_delegation_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    size = "128K"
    expected = Treegrep::ByteSizeParse.parse_cap(size)
    opts, _paths = Treegrep::CLI.parse_argv(["-e", "x", "--max-content-file-bytes", size])
    assert_equal expected, opts[:max_content_file_bytes]
    assert opts[:max_content_file_bytes_user_set]
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: APPLY_DEFAULT_MAX_CONTENT_FILE_BYTES! then BUILD_SEARCH_KWARGS — default cap reaches content_match_options (same slice as BUILD_CONTENT_MATCH_OPTIONS).
  def test_cli_default_cap_flows_to_content_match_options_after_apply_default_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    opts, _paths = Treegrep::CLI.parse_argv(%w[-e needle])
    assert_nil opts[:max_content_file_bytes]
    Treegrep::CLI.apply_default_max_content_file_bytes!(opts, "needle")
    kw = Treegrep::CLI.build_search_kwargs(opts)
    assert_equal Treegrep::CLI::DEFAULT_MAX_CONTENT_FILE_BYTES, kw[:content_match_options][:max_content_file_bytes]
  end
end
