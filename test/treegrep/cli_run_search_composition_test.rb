# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../../lib/treegrep/cli"

# Phase G composition ([PROC-IMPL_CODE_TEST_SYNC]): CLI.run argv → SearchRoot / SearchRun pipeline (no subprocess UI).
class CliRunSearchCompositionTest < Minitest::Test
  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # How: CLI.run → parse_argv → effective_search_root → run_search → text listing; in-process binding (Phase G).
  def test_cli_run_in_process_content_search_REQ_TREEGREP_CLI
    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        File.write("a.txt", "needle line\n")
        stdout, stderr = capture_io { assert_equal 0, Treegrep::CLI.run(%w[-e needle]) }
        assert_match(/needle/, stdout)
        assert_includes stderr, Treegrep::Version.version_line
      end
    end
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # How: CLI.run -V → Version.version_line on stdout; no search pipeline invoked.
  def test_cli_run_version_exits_without_search_REQ_TREEGREP_CLI
    stdout, stderr = capture_io { assert_equal 0, Treegrep::CLI.run(%w[-V]) }
    assert_equal Treegrep::Version.version_line, stdout.chomp
    assert_empty stderr
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: CLI.parse_argv --match-logic → build_search_kwargs forwards match_logic (argv→kwargs binding).
  def test_cli_parse_argv_match_logic_forwards_to_build_search_kwargs_REQ_TREEGREP_CLI
    opts, = Treegrep::CLI.parse_argv(%w[-n a -e b --match-logic or])
    kw = Treegrep::CLI.build_search_kwargs(opts)
    assert_equal :or, kw[:match_logic]
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # How: CLI.run missing queries → usage exit 1 before SearchRoot (ordering PRE).
  def test_cli_run_missing_queries_exits_usage_before_search_REQ_TREEGREP_CLI
    _stdout, stderr = capture_io { assert_equal 1, Treegrep::CLI.run(%w[]) }
    assert_match(/specify --dir, --name/i, stderr)
  end

  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [IMPL-TREEGREP_CLI] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_cli_run_directory_query_lists_dirs_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      Dir.chdir(tmpdir) do
        Dir.mkdir("FooDir")
        stdout, _stderr = capture_io { assert_equal 0, Treegrep::CLI.run(%w[-d foo]) }
        assert_includes stdout, "FooDir"
      end
    end
  end

  # [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CLI] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
  def test_cli_run_dir_with_name_exits_usage_REQ_TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH
    _stdout, stderr = capture_io { assert_equal 1, Treegrep::CLI.run(%w[-d foo -n bar]) }
    assert_match(/cannot be combined/i, stderr)
  end

  # [IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CLI] [REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH]
  def test_cli_run_dir_with_git_scope_exits_usage_REQ_TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH
    _stdout, stderr = capture_io { assert_equal 1, Treegrep::CLI.run(%w[-d foo --git-scope tracked]) }
    assert_match(/--git-scope is not supported with --dir/i, stderr)
  end
end
