# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/filename_text_match"

# REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME — exclude directory by exact basename during traversal
class SearchRootExcludeDirectoryExactNameTest < Minitest::Test
  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
  # How: REQ example 1 — tmp/app.log and src/app.rb; exclude_dir_names ['tmp']; name query app → only src/app.rb.
  def test_exclude_tmp_name_search_app_finds_src_only_REQ_TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      tmpdir_sub = File.join(tmpdir, "tmp")
      srcdir = File.join(tmpdir, "src")
      Dir.mkdir(tmpdir_sub)
      Dir.mkdir(srcdir)
      File.write(File.join(tmpdir_sub, "app.log"), "x")
      File.write(File.join(srcdir, "app.rb"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: ["tmp"]) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "app", regex: false, smart_case: false)
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("app.rb")
      refute collected.any? { |p| p.include?("#{File::SEPARATOR}tmp#{File::SEPARATOR}") }
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
  # How: REQ boundary — excluded name not present under root; traversal still completes.
  def test_exclude_nonexistent_dir_name_search_still_succeeds_REQ_TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "solo.txt"), "solo")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: ["ghost"]) do |p|
        paths << p
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("solo.txt")
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
  # How: Exact basename only — tmp2 is not excluded when list contains tmp.
  def test_exclude_tmp_does_not_exclude_tmp2_REQ_TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      t2 = File.join(tmpdir, "tmp2")
      Dir.mkdir(t2)
      File.write(File.join(t2, "app.rb"), "z")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: ["tmp"]) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "app", regex: false, smart_case: false)
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("app.rb")
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: validate + traverse passes exclude_dir_names through to Find.prune behavior.
  def test_traverse_after_validate_honors_exclude_dir_names_REQ_TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      skip_dir = File.join(tmpdir, "vendor")
      Dir.mkdir(skip_dir)
      File.write(File.join(skip_dir, "hit.rb"), "code")
      File.write(File.join(tmpdir, "ok.rb"), "code")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "",
        exclude_dir_names: ["vendor"]
      ) do |p|
        paths << p if Treegrep::FilenameTextMatch.keep_path?(p, ".rb", regex: false, smart_case: false)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("ok.rb")
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
  # How: REQ [22] example — tmp/app.log, vendor/app.rb, src/app.rb; exclude ['tmp','vendor']; name app → only src/app.rb.
  def test_exclude_tmp_and_vendor_name_search_app_only_src_REQ_TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      %w[tmp vendor src].each { |d| Dir.mkdir(File.join(tmpdir, d)) }
      File.write(File.join(tmpdir, "tmp", "app.log"), "x")
      File.write(File.join(tmpdir, "vendor", "app.rb"), "y")
      File.write(File.join(tmpdir, "src", "app.rb"), "z")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: %w[tmp vendor]) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "app", regex: false, smart_case: false)
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("#{File::SEPARATOR}src#{File::SEPARATOR}app.rb")
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME]
  # How: REQ [22] boundary — duplicate exclude entries yield same matches as deduped list.
  def test_duplicate_exclude_dir_names_same_as_uniq_list_REQ_TREEGREP_EXCLUDE_MULTIPLE_DIRECTORIES_EXACT_NAME
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      %w[tmp vendor src].each { |d| Dir.mkdir(File.join(tmpdir, d)) }
      File.write(File.join(tmpdir, "tmp", "app.log"), "x")
      File.write(File.join(tmpdir, "vendor", "app.rb"), "y")
      File.write(File.join(tmpdir, "src", "app.rb"), "z")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      with_dupes = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: %w[tmp tmp vendor vendor]) do |p|
        with_dupes << p if Treegrep::FilenameTextMatch.keep_path?(p, "app", regex: false, smart_case: false)
      end
      deduped = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: %w[tmp vendor]) do |p|
        deduped << p if Treegrep::FilenameTextMatch.keep_path?(p, "app", regex: false, smart_case: false)
      end
      assert_equal deduped.sort, with_dupes.sort
    end
  end
end

# REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH — exclude directory by path relative to search root
class SearchRootExcludeDirectoryRelativePathTest < Minitest::Test
  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
  # How: REQ [23] example — src/tmp/a.txt and test/tmp/b.txt; exclude relative ['src/tmp'] → only b.txt visited.
  def test_exclude_src_tmp_keeps_test_tmp_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      src_tmp = File.join(tmpdir, "src", "tmp")
      test_tmp = File.join(tmpdir, "test", "tmp")
      FileUtils.mkdir_p(src_tmp)
      FileUtils.mkdir_p(test_tmp)
      File.write(File.join(src_tmp, "a.txt"), "a")
      File.write(File.join(test_tmp, "b.txt"), "b")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_relative_paths: ["src/tmp"]) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("#{File::SEPARATOR}b.txt")
      refute paths.any? { |p| p.include?("#{File::SEPARATOR}src#{File::SEPARATOR}tmp#{File::SEPARATOR}") }
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
  # How: Basename exclude 'tmp' prunes both trees; relative 'src/tmp' only prunes src (contrast).
  def test_basename_tmp_excludes_both_tmp_dirs_relative_only_src_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      %w[src/tmp test/tmp].each do |rel|
        FileUtils.mkdir_p(File.join(tmpdir, *rel.split("/")))
      end
      File.write(File.join(tmpdir, "src", "tmp", "a.txt"), "a")
      File.write(File.join(tmpdir, "test", "tmp", "b.txt"), "b")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      rel_only = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_relative_paths: ["src/tmp"]) do |p|
        rel_only << p if p.end_with?(".txt")
      end
      base_only = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_names: ["tmp"]) do |p|
        base_only << p if p.end_with?(".txt")
      end
      assert_equal 1, rel_only.size
      assert_equal 0, base_only.size
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
  # How: Non-existent relative path under root; traversal still succeeds.
  def test_exclude_nonexistent_relative_path_search_still_succeeds_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "solo.txt"), "solo")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_relative_paths: ["no/such/dir"]) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
  # How: validate + traverse forwards exclude_dir_relative_paths.
  def test_traverse_after_validate_honors_exclude_dir_relative_paths_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      FileUtils.mkdir_p(File.join(tmpdir, "build", "out"))
      File.write(File.join(tmpdir, "build", "out", "x.rb"), "x")
      FileUtils.mkdir_p(File.join(tmpdir, "lib"))
      File.write(File.join(tmpdir, "lib", "y.rb"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "",
        exclude_dir_relative_paths: ["build/out"]
      ) do |p|
        paths << p if Treegrep::FilenameTextMatch.keep_path?(p, ".rb", regex: false, smart_case: false)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("y.rb")
    end
  end
end

# REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX — exclude directory when canonical relative path matches a regex
class SearchRootExcludeDirectoryRelativeRegexTest < Minitest::Test
  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
  # How: REQ [24] example — ^build/ prunes build/debug and build/release; src/c.txt remains.
  def test_regex_build_prefix_ignores_build_trees_keeps_src_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      FileUtils.mkdir_p(File.join(tmpdir, "build", "debug"))
      FileUtils.mkdir_p(File.join(tmpdir, "build", "release"))
      FileUtils.mkdir_p(File.join(tmpdir, "src"))
      File.write(File.join(tmpdir, "build", "debug", "a.txt"), "a")
      File.write(File.join(tmpdir, "build", "release", "b.txt"), "b")
      File.write(File.join(tmpdir, "src", "c.txt"), "c")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_relative_path_regexes: ["^build/"]) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("#{File::SEPARATOR}c.txt")
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
  # How: Invalid pattern fails before Find (invalid-regex error).
  def test_invalid_exclude_dir_regex_raises_before_traverse_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidExcludeDirRegexError) do
        Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_relative_path_regexes: ["("]) do |_p|
          flunk "traverse should not run"
        end
      end
      assert_match(/invalid exclude-directory regex/i, err.message)
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
  # How: validate + traverse forwards exclude_dir_relative_path_regexes; compile failure still typed.
  def test_traverse_after_validate_invalid_exclude_regex_raises_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidExcludeDirRegexError) do
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "", "needle",
          exclude_dir_relative_path_regexes: ["["]
        ) { |_p| flunk "traverse should not run" }
      end
      assert_match(/invalid exclude-directory regex/i, err.message)
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
  # How: COMPILED_EXCLUDE_DIR_RELATIVE_PATH_REGEXES! compiles each pattern; step 4 prunes if ANY re.match?(rel) — union of two disjoint subtree patterns; OUTPUT effect: only files outside both subtrees are yielded.
  def test_multiple_exclude_dir_regexes_union_prunes_distinct_subtrees_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      FileUtils.mkdir_p(File.join(tmpdir, "vendor", "lib"))
      FileUtils.mkdir_p(File.join(tmpdir, "staging", "tmp"))
      FileUtils.mkdir_p(File.join(tmpdir, "app"))
      File.write(File.join(tmpdir, "vendor", "lib", "v.txt"), "v")
      File.write(File.join(tmpdir, "staging", "tmp", "s.txt"), "s")
      File.write(File.join(tmpdir, "app", "ok.txt"), "ok")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        exclude_dir_relative_path_regexes: ["^vendor/", "^staging/"]
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("#{File::SEPARATOR}ok.txt")
    end
  end

  # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
  # How: Valid regex matching no directory — full tree still walked.
  def test_regex_matching_no_directory_prunes_nothing_REQ_TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "only.txt"), "z")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, exclude_dir_relative_path_regexes: ["^nomatch/"]) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end
end
