# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS — basename must not end with any listed extension
class SearchRootExcludeExtensionsTest < Minitest::Test
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  def test_exclude_python_keeps_rb_and_readme_REQ_TREEGREP_EXCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "r")
      File.write(File.join(tmpdir, "app.py"), "p")
      File.write(File.join(tmpdir, "README"), "d")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_extensions: [".py"]) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[README app.rb].sort, paths.sort
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_exclude_wins_when_same_extension_in_include_and_exclude_REQ_TREEGREP_EXCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "a")
      File.write(File.join(tmpdir, "b.py"), "b")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        include_extensions: %w[.rb .py],
        exclude_extensions: [".py"]
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal ["a.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # How: normalized_extension_suffix_gate (shared) — falsy false → nil before Array() (no exclude gate); OUTPUT same as
  #      empty list: all regular files eligible (matches IMPL essence + lib/treegrep/search_root.rb gate comment).
  def test_exclude_extensions_false_means_no_extension_gate_REQ_TREEGREP_EXCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "a")
      File.write(File.join(tmpdir, "b.py"), "b")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_extensions: false) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[a.rb b.py].sort, paths.sort
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  def test_empty_exclude_extensions_list_does_not_filter_REQ_TREEGREP_EXCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "a")
      File.write(File.join(tmpdir, "b.py"), "b")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_extensions: []) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[a.rb b.py].sort, paths.sort
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_forwards_exclude_extensions_REQ_TREEGREP_EXCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x")
      File.write(File.join(tmpdir, "y.py"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", exclude_extensions: %w[py]
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal ["x.rb"], paths.sort
    end
  end
end
