# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH — git_scope :specific_commit + commit_ref
# REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH — include_deleted for commit-based scopes
# REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH — path-based matching for deleted paths when include_deleted true
# REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH — include_renamed for rename/copy paths in commit scopes
# REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH — history_content_source working_tree_only for content reads
# REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH — history_content_source commit_snapshot + git cat-file
class GitSpecificCommitScopeTest < Minitest::Test
  def setup
    skip "git not available" unless git_available?
  end

  def git_available?
    _o, _e, st = Open3.capture3("git", "--version")
    st.success?
  end

  def init_repo!(root)
    assert system({ "GIT_TERMINAL_PROMPT" => "0" }, "git", "-C", root, "init", "-q"), "git init failed"
    assert system("git", "-C", root, "config", "user.email", "test@example.com"), "git config email"
    assert system("git", "-C", root, "config", "user.name", "test"), "git config name"
  end

  # Fixture: commit c1 adds keep.rb; c2 adds old.rb; c3 deletes old.rb. HEAD is the deletion commit (diff-tree lists deleted old.rb).
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  def repo_keep_addold_deleteold_at_head!(root, old_content: "o\n")
    init_repo!(root)
    File.write(File.join(root, "keep.rb"), "k\n")
    assert system("git", "-C", root, "add", "keep.rb"), "git add keep"
    assert system("git", "-C", root, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
    File.write(File.join(root, "old.rb"), old_content)
    assert system("git", "-C", root, "add", "old.rb"), "git add old"
    assert system("git", "-C", root, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
    assert system("git", "-C", root, "rm", "-q", "old.rb"), "git rm"
    assert system("git", "-C", root, "commit", "-m", "del", "--no-verify", "-q"), "git del"
    `git -C #{root} rev-parse HEAD`.strip
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_only_paths_touched_in_that_commit_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "a\n")
      File.write(File.join(tmpdir, "README.md"), "b\n")
      assert system("git", "-C", tmpdir, "add", "app.rb", "README.md"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "first", "--no-verify", "-q"), "git commit"
      first = `git -C #{tmpdir} rev-parse HEAD`.strip

      File.write(File.join(tmpdir, "other.rb"), "c\n")
      assert system("git", "-C", tmpdir, "add", "other.rb"), "git add other"
      assert system("git", "-C", tmpdir, "commit", "-m", "second", "--no-verify", "-q"), "git commit 2"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: first
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[README.md app.rb], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_invalid_ref_raises_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRun::InvalidGitCommitRefError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          git_scope: :specific_commit,
          commit_ref: "nope_not_a_commit_#{Time.now.to_i}"
        ) { |_p| flunk "should not yield" }
      end
      assert_operator err.message.to_s.strip.length, :>, 0
    end
  end

  # Procedure: GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET — OUTPUT empty touched Set ⇒ traverse yields no files (same effect as membership gate; SearchRoot helper is private).
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: S09.GREEN — assert OUTPUT matches pseudo-code: empty diff-tree name-status ⇒ no eligible paths ([PROC-IMPL_CODE_TEST_SYNC] Phase E).
  def test_GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET_empty_commit_OUTPUT_set_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      assert system("git", "-C", tmpdir, "commit", "--allow-empty", "-m", "empty", "--no-verify", "-q"), "empty commit"
      oid = `git -C #{tmpdir} rev-parse HEAD`.strip
      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: oid
      ) { |p| paths << p }
      assert_empty paths
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_deletion_commit_excludes_deleted_when_include_deleted_false_REQ_TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      File.write(File.join(tmpdir, "old.rb"), "o\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "old.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      del_oid = `git -C #{tmpdir} rev-parse HEAD`.strip
      assert system("git", "-C", tmpdir, "checkout", "HEAD~1", "-q"), "checkout parent"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: false
      ) { |p| paths << File.basename(p) }
      assert_equal [], paths
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_deletion_commit_includes_deleted_when_include_deleted_true_REQ_TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      del_oid = repo_keep_addold_deleteold_at_head!(tmpdir)
      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true
      ) { |p| paths << File.basename(p) }
      assert_equal %w[old.rb], paths.sort
    end
  end

  # Procedure: EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE — OUTPUT/effect: no supplemental yields when lower_bound OR upper_bound (search_root.rb next if lower_bound || upper_bound).
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: S09.SYNC — assert callback never receives deleted basename when after_time + time_field :modified (mtime bounds active); deletion-only commit has no in-walk files so paths stay empty ([PROC-IMPL_CODE_TEST_SYNC] Phase F).
  def test_each_commit_scope_path_missing_from_worktree_skips_supplemental_when_after_time_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      del_oid = repo_keep_addold_deleteold_at_head!(tmpdir)
      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true,
        after_time: "1990-01-01",
        time_field: :modified
      ) { |p| paths << File.basename(p) }

      assert_empty paths
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_include_deleted_filename_match_deleted_path_at_tip_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      del_oid = repo_keep_addold_deleteold_at_head!(tmpdir)
      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "old", "",
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_equal %w[old.rb], hits.sort
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_include_deleted_content_and_name_and_excludes_deleted_for_content_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      del_oid = repo_keep_addold_deleteold_at_head!(tmpdir, old_content: "secret\n")
      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "old", "secret",
        match_logic: :and,
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_empty hits
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_rename_commit_includes_old_and_new_paths_by_default_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "old.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      assert system("git", "-C", tmpdir, "mv", "old.rb", "new.rb"), "git mv"
      assert system("git", "-C", tmpdir, "commit", "-m", "rename", "--no-verify", "-q"), "git rename"
      rename_oid = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: rename_oid
      ) { |p| paths << File.basename(p) }
      assert_equal %w[new.rb old.rb], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_rename_commit_include_renamed_false_only_new_path_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "old.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      assert system("git", "-C", tmpdir, "mv", "old.rb", "new.rb"), "git mv"
      assert system("git", "-C", tmpdir, "commit", "-m", "rename", "--no-verify", "-q"), "git rename"
      rename_oid = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: rename_oid,
        include_renamed: false
      ) { |p| paths << File.basename(p) }
      assert_equal %w[new.rb], paths
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_rename_filename_match_old_name_without_include_deleted_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "old.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      assert system("git", "-C", tmpdir, "mv", "old.rb", "new.rb"), "git mv"
      assert system("git", "-C", tmpdir, "commit", "-m", "rename", "--no-verify", "-q"), "git rename"
      rename_oid = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "old", "",
        git_scope: :specific_commit,
        commit_ref: rename_oid,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_equal %w[old.rb], hits.sort
    end
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_commit_snapshot_matches_content_from_commit_not_worktree_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "old_token\n")
      assert system("git", "-C", tmpdir, "add", "app.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      c1 = `git -C #{tmpdir} rev-parse HEAD`.strip
      File.write(File.join(tmpdir, "app.rb"), "new_token\n")

      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "old_token",
        git_scope: :specific_commit,
        commit_ref: c1,
        history_content_source: :commit_snapshot,
        content_match_options: { regex: false, smart_case: false },
        filename_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_equal %w[app.rb], hits
    end
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_commit_snapshot_matches_deleted_file_from_prior_commit_snapshot_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c0", "--no-verify", "-q"), "git c0"
      File.write(File.join(tmpdir, "gone.rb"), "snapshot_secret\n")
      assert system("git", "-C", tmpdir, "add", "gone.rb"), "git add gone"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      had_file = `git -C #{tmpdir} rev-parse HEAD`.strip
      assert system("git", "-C", tmpdir, "rm", "-q", "gone.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"

      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "snapshot_secret",
        git_scope: :specific_commit,
        commit_ref: had_file,
        history_content_source: :commit_snapshot,
        content_match_options: { regex: false, smart_case: false },
        filename_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_equal %w[gone.rb], hits.sort
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_content_matches_working_tree_when_history_content_source_working_tree_only_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "old\n")
      assert system("git", "-C", tmpdir, "add", "app.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      c1 = `git -C #{tmpdir} rev-parse HEAD`.strip
      File.write(File.join(tmpdir, "app.rb"), "token\n")

      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "token",
        git_scope: :specific_commit,
        commit_ref: c1,
        history_content_source: :working_tree_only,
        content_match_options: { regex: false, smart_case: false },
        filename_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_equal %w[app.rb], hits
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_include_deleted_no_content_match_for_missing_file_working_tree_only_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      File.write(File.join(tmpdir, "deleted.rb"), "secret\n")
      assert system("git", "-C", tmpdir, "add", "deleted.rb"), "git add deleted"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "deleted.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      del_oid = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "secret",
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true,
        history_content_source: :working_tree_only,
        content_match_options: { regex: false, smart_case: false },
        filename_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_empty hits
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_each_matching_invalid_history_content_source_with_specific_commit_raises_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"
      oid = `git -C #{tmpdir} rev-parse HEAD`.strip
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRun::InvalidSearchRunOptionError) do
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "", "x",
          git_scope: :specific_commit,
          commit_ref: oid,
          history_content_source: :object_database,
          content_match_options: { regex: false, smart_case: false },
          filename_match_options: { regex: false, smart_case: false }
        ) { |_p| flunk "should not yield" }
      end
      assert_match(/history_content_source/i, err.message)
    end
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  def test_specific_commit_scope_non_git_root_raises_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          git_scope: :specific_commit,
          commit_ref: "abc123"
        ) { |_p| flunk "should not yield" }
      end
      assert_match(/not a git repository/i, err.message)
    end
  end
end
