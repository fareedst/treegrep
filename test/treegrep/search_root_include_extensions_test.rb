# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS — basename must end with one listed extension
class SearchRootIncludeExtensionsTest < Minitest::Test
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_include_ruby_only_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "r")
      File.write(File.join(tmpdir, "app.py"), "p")
      File.write(File.join(tmpdir, "README"), "d")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, include_extensions: [".rb"]) do |p|
        paths << File.basename(p)
      end
      assert_equal ["app.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_empty_include_extensions_list_does_not_filter_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "r")
      File.write(File.join(tmpdir, "b.txt"), "t")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, include_extensions: []) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[a.rb b.txt].sort, paths.sort
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_forwards_include_extensions_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x")
      File.write(File.join(tmpdir, "y.py"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", include_extensions: %w[rb]
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal ["x.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_multiple_extensions_or_match_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "a")
      File.write(File.join(tmpdir, "b.py"), "b")
      File.write(File.join(tmpdir, "c.md"), "c")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, include_extensions: [".rb", ".py"]) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[a.rb b.py].sort, paths.sort
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # How: Degenerate "." entries are dropped; if none left, same as empty list (no filter).
  def test_dot_only_list_does_not_filter_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      File.write(File.join(tmpdir, "y.rb"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, include_extensions: ["."]) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[x.txt y.rb].sort, paths.sort
    end
  end
end
