# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../../lib/treegrep/directory_basename_text_match"

class DirectoryBasenameTextMatchTest < Minitest::Test
  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_query_foo_matches_foo_bar_dir_ci_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      dir = File.join(tmpdir, "FooBar")
      Dir.mkdir(dir)
      assert Treegrep::DirectoryBasenameTextMatch.keep_path?(dir, "foo")
    end
  end

  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_query_foo_does_not_match_notes_dir_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      dir = File.join(tmpdir, "notes")
      Dir.mkdir(dir)
      refute Treegrep::DirectoryBasenameTextMatch.keep_path?(dir, "foo")
    end
  end

  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_regular_file_path_never_matches_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      file = File.join(tmpdir, "foo.txt")
      File.write(file, "x")
      refute Treegrep::DirectoryBasenameTextMatch.keep_path?(file, "foo")
    end
  end
end