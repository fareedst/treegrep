# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "json"
require "open3"
require "shellwords"
require_relative "../../lib/treegrep/cli"

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
# [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
class CliTest < Minitest::Test
  def treegrep_bin
    File.expand_path("../../bin/treegrep", __dir__)
  end

  def run_bin(argv, chdir:)
    Dir.chdir(chdir) do
      Open3.capture3("ruby", treegrep_bin, *Array(argv))
    end
  end

  def test_content_only_text_line_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "hello matching world")
      stdout, stderr, status = run_bin(%w[-e matching], chdir: tmp)
      assert status.success?, stderr
      assert_match(/matching world/, stdout)
      assert_includes stderr, Treegrep::Version.version_line
    end
  end

  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_text_style_grouped_content_shows_path_header_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "one\ntwo\nthree\n")
      stdout, stderr, status = run_bin(%w[-e two], chdir: tmp)
      assert status.success?, stderr
      assert_includes stdout, "a.txt"
      assert_match(/^\s+2\t/, stdout)
      refute_match(/:2:/, stdout) # not legacy plain shape
    end
  end

  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_text_style_invalid_argument_exit_usage_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    skip "bin missing" unless File.file?(treegrep_bin)

    _out, err, st = Open3.capture3("ruby", treegrep_bin, "-e", "x", "--text-style", "nope")
    assert_equal 1, st.exitstatus
    assert_match(/invalid argument|invalid/i, err + _out)
  end

  def test_name_only_lists_path_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "foo.rb"), "x")
      stdout, stderr, status = run_bin(%w[-n .rb], chdir: tmp)
      assert status.success?, stderr
      assert stdout.end_with?("foo.rb\n"), stdout
      assert_includes stderr, Treegrep::Version.version_line
    end
  end

  def test_json_format_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "x.txt"), "abc")
      stdout, stderr, status = run_bin(%w[-e b --format json], chdir: tmp)
      assert status.success?, stderr
      doc = JSON.parse(stdout)
      assert doc.key?("matches")
      assert doc["matches"].is_a?(Array)
      assert_includes stderr, Treegrep::Version.version_line
    end
  end

  def test_count_only_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "z")
      File.write(File.join(tmp, "b.txt"), "z")
      stdout, stderr, status = run_bin(%w[-e z --count], chdir: tmp)
      assert status.success?, stderr
      assert_equal "2 matches\n", stdout
      assert_includes stderr, Treegrep::Version.version_line
    end
  end

  def test_invalid_content_regex_exit_error_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "x")
      stdout, stderr, status = run_bin(%w[-e ( --content-regex], chdir: tmp)
      assert_equal 2, status.exitstatus
      combined = stderr + stdout
      assert_match(/Invalid content regex|RegexpError/i, combined)
    end
  end

  def test_cli_run_help_and_invalid_option_exit_codes
    stdout, = capture_io { assert_equal 0, Treegrep::CLI.run(%w[--help]) }
    assert_includes stdout, "CLI usage"
    assert_includes stdout, Treegrep::Version.version_line
    stdout_h, = capture_io { assert_equal 0, Treegrep::CLI.run(%w[-h]) }
    assert_includes stdout_h, Treegrep::Version.version_line
    _, stderr = capture_io { assert_equal 1, Treegrep::CLI.run(%w[--not-a-real-flag-ever]) }
    assert_match(/invalid option/i, stderr)
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  def test_stdout_text_color_disabled_when_no_color_flag
    refute Treegrep::CLI.stdout_text_color_enabled?({ no_color: true })
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  def test_stdout_text_color_disabled_when_no_color_env_set
    orig = ENV["NO_COLOR"]
    ENV["NO_COLOR"] = "1"
    refute Treegrep::CLI.stdout_text_color_enabled?({ no_color: false })
  ensure
    ENV["NO_COLOR"] = orig
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  def test_text_stdout_has_no_ansi_when_no_color_env
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "hit.txt"), "needle here")
      orig = ENV["NO_COLOR"]
      ENV["NO_COLOR"] = "1"
      stdout, _stderr, st = run_bin(%w[-e needle], chdir: tmp)
      assert st.success?, _stderr
      refute_match(/\e/, stdout)
    ensure
      ENV["NO_COLOR"] = orig
    end
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  def test_stdout_text_color_follows_tty_when_env_and_flag_allow
    orig = ENV["NO_COLOR"]
    ENV["NO_COLOR"] = ""
    $stdout.stub(:tty?, true) do
      assert Treegrep::CLI.stdout_text_color_enabled?({ no_color: false })
    end
    $stdout.stub(:tty?, false) do
      refute Treegrep::CLI.stdout_text_color_enabled?({ no_color: false })
    end
  ensure
    ENV["NO_COLOR"] = orig
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  def test_no_header_suppresses_stderr_report_line_matches_stdout_unchanged
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "hello matching world")
      out_plain, err_plain, st1 = run_bin(%w[-e matching], chdir: tmp)
      out_quiet, err_quiet, st2 = run_bin(%w[-e matching --no-header], chdir: tmp)
      _out_alias, err_alias, st3 = run_bin(%w[-e matching --quiet-header], chdir: tmp)
      assert st1.success? && st2.success? && st3.success?, [err_plain, err_quiet, err_alias].join
      assert_equal out_plain, out_quiet
      assert_equal out_plain, _out_alias
      refute_includes err_quiet, Treegrep::Version.version_line
      refute_includes err_alias, Treegrep::Version.version_line
    end
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  def test_parse_argv_1g_suffix_maps_to_one_gib_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    opts, _paths = Treegrep::CLI.parse_argv(%w[-e foo --max-content-file-bytes 1G])
    assert_equal 1_073_741_824, opts[:max_content_file_bytes]
    assert opts[:max_content_file_bytes_user_set]
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  def test_parse_argv_max_content_size_alias_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    opts, _paths = Treegrep::CLI.parse_argv(%w[-e foo --max-content-size 512M])
    assert_equal 512 * 1024**2, opts[:max_content_file_bytes]
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  def test_invalid_max_content_size_exit_usage_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    _out, err = capture_io { assert_equal 1, Treegrep::CLI.run(%w[-e x --max-content-file-bytes 12x]) }
    assert_match(/invalid|argument/i, err)
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  def test_apply_default_1gib_when_content_and_no_flag_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    opts, _paths = Treegrep::CLI.parse_argv(%w[-e needle])
    assert_nil opts[:max_content_file_bytes]
    refute opts[:max_content_file_bytes_user_set]
    Treegrep::CLI.apply_default_max_content_file_bytes!(opts, "needle")
    assert_equal Treegrep::CLI::DEFAULT_MAX_CONTENT_FILE_BYTES, opts[:max_content_file_bytes]
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  def test_opt_out_unlimited_omits_max_content_in_match_options_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    opts, _paths = Treegrep::CLI.parse_argv(%w[-e needle --max-content-file-bytes unlimited])
    assert opts[:max_content_file_bytes_user_set]
    Treegrep::CLI.apply_default_max_content_file_bytes!(opts, "needle")
    assert_equal 0, opts[:max_content_file_bytes]
    kw = Treegrep::CLI.build_search_kwargs(opts)
    refute kw[:content_match_options].key?(:max_content_file_bytes)
  end

  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  def test_help_mentions_content_cap_semantics_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    stdout, = capture_io { assert_equal 0, Treegrep::CLI.run(%w[--help]) }
    assert_includes stdout, "1 GiB"
    assert_includes stdout, "file size >="
  end

  # [IMPL-TREEGREP_VERSION_METADATA] [ARCH-TREEGREP_VERSION_METADATA] [REQ-TREEGREP_VERSION_METADATA]
  def test_version_prints_line_and_exits_ok_no_search_query
    skip "bin missing" unless File.file?(treegrep_bin)

    %w[--version -V].each do |flag|
      stdout, stderr, status = Open3.capture3("ruby", treegrep_bin, flag)
      assert status.success?, stderr
      assert_equal "#{Treegrep::Version.version_line}\n", stdout
      assert_empty stderr
    end
  end
end
