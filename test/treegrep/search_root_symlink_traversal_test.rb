# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_match"

# REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT
# REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH
class SearchRootSymlinkTraversalTest < Minitest::Test
  def try_symlink(target, link)
    File.symlink(target, link)
    true
  rescue NotImplementedError, SystemCallError
    false
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
  # How: Example 1 — app.rb exists only under an external directory reached from the project root solely via linked_src; default does not traverse the symlink → no match.
  def test_default_does_not_search_through_symlink_dir_REQ_TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      external = File.join(tmpdir, "external_tree")
      Dir.mkdir(external)
      File.write(File.join(external, "app.rb"), "# app\n")
      project = File.join(tmpdir, "project")
      Dir.mkdir(project)
      link = File.join(project, "linked_src")
      skip "symlinks not supported in this environment" unless try_symlink(File.expand_path(external), link)

      effective = Treegrep::SearchRoot.effective_search_root("project", process_cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "app", ""
      ) { |p| paths << p }

      assert_empty paths, "must not traverse symlink to reach files outside the non-link tree"
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
  # How: Example 1 — linked_src → src (relative); src/app.rb lives only under the symlink path from project root (no project/src); default name search for app does not traverse the link.
  def test_default_linked_src_relative_to_peer_src_not_searched_REQ_TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      src = File.join(tmpdir, "src")
      Dir.mkdir(src)
      File.write(File.join(src, "app.rb"), "# app\n")
      project = File.join(tmpdir, "project")
      Dir.mkdir(project)
      link = File.join(project, "linked_src")
      skip "symlinks not supported in this environment" unless try_symlink(File.join("..", "src"), link)

      effective = Treegrep::SearchRoot.effective_search_root("project", process_cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "app", ""
      ) { |p| paths << p }

      assert_empty paths, "must not reach app.rb only visible via linked_src → src when follow_symlinks is default false"
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
  # How: Boundary — symlink file is not yielded.
  def test_symlink_file_not_eligible_REQ_TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      real = File.join(tmpdir, "real.txt")
      File.write(real, "x\n")
      sl = File.join(tmpdir, "link.txt")
      skip "symlinks not supported in this environment" unless try_symlink("real.txt", sl)

      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective) { |p| paths << p }

      assert paths.any? { |p| p.end_with?("#{File::SEPARATOR}real.txt") }
      refute paths.any? { |p| p.end_with?("#{File::SEPARATOR}link.txt") }
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT] [REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT]
  # How: Opt-in — follow_symlinks true traverses symlink directory to the external tree.
  def test_follow_symlinks_true_searches_through_link_REQ_TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      external = File.join(tmpdir, "external_tree")
      Dir.mkdir(external)
      File.write(File.join(external, "app.rb"), "# app\n")
      project = File.join(tmpdir, "project")
      Dir.mkdir(project)
      link = File.join(project, "linked_src")
      skip "symlinks not supported in this environment" unless try_symlink(File.expand_path(external), link)

      effective = Treegrep::SearchRoot.effective_search_root("project", process_cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "app", "", follow_symlinks: true
      ) { |p| paths << p }

      assert_equal 1, paths.size
      assert_match(/app\.rb\z/, paths.first)
      assert_includes paths.first, "linked_src"
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
  # How: [42] Example 1 — linked_src → src (relative); follow_symlinks true yields a path under linked_src.
  def test_follow_symlinks_linked_src_to_src_app_eligible_REQ_TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      src = File.join(tmpdir, "src")
      Dir.mkdir(src)
      File.write(File.join(src, "app.rb"), "# app\n")
      link = File.join(tmpdir, "linked_src")
      skip "symlinks not supported in this environment" unless try_symlink("src", link)

      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "app", "", follow_symlinks: true
      ) { |p| paths << p }

      assert paths.any? { |p| p.include?("linked_src") && p.end_with?("app.rb") },
             "expected at least one match via linked_src path, got #{paths.inspect}"
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
  # How: [42] Cyclic symlinks — walk terminates; no runaway path count; no repeated path strings; same inode may appear under distinct path strings (boundary).
  def test_follow_symlinks_cycle_terminates_no_runaway_REQ_TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a")
      b = File.join(tmpdir, "b")
      Dir.mkdir(a)
      Dir.mkdir(b)
      File.write(File.join(a, "x.txt"), "x\n")
      skip "symlinks not supported in this environment" unless try_symlink(File.join("..", "b"), File.join(a, "loop"))
      skip "symlinks not supported in this environment" unless try_symlink(File.join("..", "a"), File.join(b, "loop"))

      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      all_paths = []
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective, follow_symlinks: true) do |p|
        all_paths << p
        hits << p if p.end_with?("x.txt")
      end

      assert_operator all_paths.size, :<, 50, "traverse should not explode on symlink cycle"
      assert_equal all_paths.size, all_paths.uniq.size, "no path string should be yielded twice"
      refute_empty hits
      inodes = hits.map { |p| st = File.stat(p); [st.dev, st.ino] }.uniq
      assert_equal 1, inodes.size, "x.txt hits should be one inode, got #{hits.inspect}"
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH] [REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH]
  # How: [42] Boundary — same file inode reachable via two symlink paths; each searched path string is reported (no canonical dedupe).
  def test_follow_symlinks_same_inode_two_distinct_path_strings_REQ_TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      ext = File.join(tmpdir, "ext")
      Dir.mkdir(ext)
      File.write(File.join(ext, "app.rb"), "# app\n")
      project = File.join(tmpdir, "project")
      Dir.mkdir(project)
      l1 = File.join(project, "link1")
      l2 = File.join(project, "link2")
      skip "symlinks not supported in this environment" unless try_symlink(File.join("..", "ext"), l1)
      skip "symlinks not supported in this environment" unless try_symlink(File.join("..", "ext"), l2)

      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(project))
      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "app", "", follow_symlinks: true
      ) { |p| paths << p }

      assert_equal 2, paths.size, "expected one match per symlink path, got #{paths.inspect}"
      assert_equal paths.size, paths.uniq.size
      inodes = paths.map { |p| st = File.stat(p); [st.dev, st.ino] }.uniq
      assert_equal 1, inodes.size
      assert(paths.any? { |p| p.include?("link1") })
      assert(paths.any? { |p| p.include?("link2") })
    end
  end
end
