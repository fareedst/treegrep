# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "json"
require "shellwords"
require_relative "../../lib/treegrep/cli"

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
class CliTest < Minitest::Test
  def treegrep_bin
    File.expand_path("../../bin/treegrep", __dir__)
  end

  def run_bin(argv, chdir:)
    Dir.chdir(chdir) do
      cmd = Shellwords.join(["ruby", treegrep_bin] + Array(argv))
      `#{cmd} 2>&1`.dup.force_encoding(Encoding::UTF_8)
    end
  end

  def test_content_only_text_line_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "hello matching world")
      out = run_bin(%w[-e matching], chdir: tmp)
      assert_equal 0, $?.exitstatus, out
      assert_match(/matching world$/, out.lines.first.chomp)
    end
  end

  def test_name_only_lists_path_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "foo.rb"), "x")
      out = run_bin(%w[-n .rb], chdir: tmp)
      assert_equal 0, $?.exitstatus, out
      assert out.end_with?("foo.rb\n"), out
    end
  end

  def test_json_format_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "x.txt"), "abc")
      out = run_bin(%w[-e b --format json], chdir: tmp)
      assert_equal 0, $?.exitstatus, out
      doc = JSON.parse(out)
      assert doc.key?("matches")
      assert doc["matches"].is_a?(Array)
    end
  end

  def test_count_only_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "z")
      File.write(File.join(tmp, "b.txt"), "z")
      out = run_bin(%w[-e z --count], chdir: tmp)
      assert_equal 0, $?.exitstatus, out
      assert_equal "2 matches\n", out
    end
  end

  def test_invalid_content_regex_exit_error_REQ_TREEGREP_CLI
    skip "bin missing" unless File.file?(treegrep_bin)

    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, "a.txt"), "x")
      out = run_bin(%w[-e ( --content-regex], chdir: tmp)
      assert_equal 2, $?.exitstatus, out
      assert_match(/Invalid content regex|RegexpError/i, out)
    end
  end

  def test_cli_run_help_and_invalid_option_exit_codes
    stdout, = capture_io { assert_equal 0, Treegrep::CLI.run(%w[--help]) }
    assert_includes stdout, "CLI usage"
    _, stderr = capture_io { assert_equal 1, Treegrep::CLI.run(%w[--not-a-real-flag-ever]) }
    assert_match(/invalid option/i, stderr)
  end
end
