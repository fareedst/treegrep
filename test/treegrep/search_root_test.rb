# frozen_string_literal: true

require "securerandom"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# test group: FUNCTION EFFECTIVE_SEARCH_ROOT — REQ-TREEGREP_DEFAULT_SEARCH_ROOT
class SearchRootEffectiveSearchRootDefaultBranchTest < Minitest::Test
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # Validates pseudo-code: when user_root_path is absent or "", EFFECTIVE_SEARCH_ROOT canonicalizes process_cwd
  # and returns absolute_directory_path (same as CANONICAL_DIRECTORY_PATH(process_cwd) on success).
  def test_effective_search_root_empty_string_uses_canonical_cwd_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: Asserts FUNCTION EFFECTIVE_SEARCH_ROOT THEN-branch OUTPUT (RETURN cwd_result / CANONICAL_DIRECTORY_PATH).
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      # OUTPUT: absolute_directory_path equal to realpath of cwd for existing directory (CONTRACT EFFECTIVE_SEARCH_ROOT).
      result = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal process_cwd, result
    end
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Omitted root (nil) same THEN-branch as empty string — API for "no root path provided".
  def test_effective_search_root_nil_user_path_uses_canonical_cwd_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      result = Treegrep::SearchRoot.effective_search_root(nil, process_cwd)
      assert_equal process_cwd, result
    end
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Whitespace-only root is not an explicit path; same THEN-branch as empty string.
  def test_effective_search_root_whitespace_only_uses_canonical_cwd_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      result = Treegrep::SearchRoot.effective_search_root("   \t  ", process_cwd)
      assert_equal process_cwd, result
    end
  end
end

# test group: CONTRACT EFFECTIVE_SEARCH_ROOT / PROCEDURE validate_process_cwd! — process_cwd preconditions
# REQ-TREEGREP_DEFAULT_SEARCH_ROOT
class SearchRootEffectiveSearchRootProcessCwdPreconditionTest < Minitest::Test
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: CONTRACT EFFECTIVE_SEARCH_ROOT INPUT + PROCEDURE validate_process_cwd! — Ruby calls validate_process_cwd! at FUNCTION EFFECTIVE_SEARCH_ROOT entry (private_class_method).
  # OUTPUT/effect: nil process_cwd → InvalidSearchRootError (message mentions process_cwd), not raw TypeError from File.realpath.
  def test_effective_search_root_nil_process_cwd_raises_invalid_search_root_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
      Treegrep::SearchRoot.effective_search_root("", nil)
    end
    assert_match(/process_cwd/i, err.message)
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: PROCEDURE validate_process_cwd! — existing path that is not a directory (EXISTS && !IS_DIRECTORY in IMPL DATA).
  # OUTPUT/effect: InvalidSearchRootError; must not return a file path as effective_root for default branch.
  def test_validate_process_cwd_non_directory_absolute_path_raises_invalid_search_root_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      file_abs = File.join(tmpdir, "not_a_directory.txt")
      File.write(file_abs, "x")
      file_abs = File.realpath(file_abs)
      assert File.file?(file_abs), "precondition: process_cwd must resolve to a plain file"
      refute File.directory?(file_abs), "precondition: process_cwd target must not be a directory"

      assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        Treegrep::SearchRoot.effective_search_root("", file_abs)
      end
    end
  end
end

# test group: FUNCTION EFFECTIVE_SEARCH_ROOT — CANONICAL_DIRECTORY_PATH(process_cwd) error path
# REQ-TREEGREP_DEFAULT_SEARCH_ROOT
class SearchRootEffectiveSearchRootDefaultBranchCanonicalCwdErrorTest < Minitest::Test
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # How: FUNCTION EFFECTIVE_SEARCH_ROOT THEN-branch via default_branch_effective_root — CANONICAL_DIRECTORY_PATH(process_cwd);
  # ON Errno::ENOENT → InvalidSearchRootError (essence_pseudocode); asserts no raw Errno from File.realpath.
  def test_effective_search_root_unresolvable_process_cwd_raises_invalid_search_root_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    bogus_cwd = "/tmp/treegrep_bogus_process_cwd_#{Process.pid}_#{SecureRandom.hex(6)}"
    refute File.exist?(bogus_cwd), "precondition: process_cwd must not exist"

    assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
      Treegrep::SearchRoot.effective_search_root("", bogus_cwd)
    end
  end
end

# test group: missing explicit root — REQ-TREEGREP_MISSING_SEARCH_ROOT
class SearchRootMissingExplicitRootTest < Minitest::Test
  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: RESOLVE_EXPLICIT_SEARCH_ROOT + CANONICAL_DIRECTORY_PATH fails → typed error names user path.
  def test_effective_search_root_missing_absolute_path_raises_names_path_REQ_TREEGREP_MISSING_SEARCH_ROOT
    missing = "/tmp/treegrep_missing_root_#{Process.pid}_#{SecureRandom.hex(4)}"
    refute File.exist?(missing), "precondition: fixture path must not exist"
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        Treegrep::SearchRoot.effective_search_root(missing, process_cwd)
      end
      assert_includes err.message, missing
    end
  end

  def test_effective_search_root_missing_relative_path_raises_names_path_REQ_TREEGREP_MISSING_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      rel = "no_such_subdir_#{SecureRandom.hex(4)}"
      refute File.exist?(File.join(process_cwd, rel)), "precondition: relative target must not exist"
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        Treegrep::SearchRoot.effective_search_root(rel, process_cwd)
      end
      assert_includes err.message, rel
    end
  end

  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: REQ boundary — blank/whitespace is not an explicit path; no RESOLVE_EXPLICIT_SEARCH_ROOT missing-path failure.
  def test_blank_user_root_not_missing_explicit_path_REQ_TREEGREP_MISSING_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      assert_equal process_cwd, Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal process_cwd, Treegrep::SearchRoot.effective_search_root("  \t  ", process_cwd)
    end
  end
end

# test group: search root must be a directory — REQ-TREEGREP_SEARCH_ROOT_DIRECTORY
class SearchRootMustBeDirectoryTest < Minitest::Test
  # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  def test_effective_search_root_file_path_requires_directory_REQ_TREEGREP_SEARCH_ROOT_DIRECTORY
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      readme = File.join(tmpdir, "README.md")
      File.write(readme, "# x")
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        Treegrep::SearchRoot.effective_search_root("README.md", process_cwd)
      end
      assert_includes err.message.downcase, "directory"
      assert_includes err.message, "README.md"
    end
  end

  # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: Symlink to directory resolves like the target directory (follow symlink policy via realpath + directory?).
  def test_effective_search_root_symlink_to_directory_resolves_REQ_TREEGREP_SEARCH_ROOT_DIRECTORY
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      realdir = File.join(tmpdir, "realdir")
      Dir.mkdir(realdir)
      linkname = File.join(tmpdir, "linkdir")
      begin
        File.symlink(realdir, linkname)
      rescue NotImplementedError, SystemCallError
        skip "symlinks not supported in this environment"
      end
      result = Treegrep::SearchRoot.effective_search_root("linkdir", process_cwd)
      assert_equal File.realpath(realdir), result
    end
  end
end
