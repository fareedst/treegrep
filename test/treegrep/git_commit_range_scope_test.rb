# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH — git_scope :commit_range + commit_range
# REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH — include_deleted for commit-based scopes
# REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH — path-based matching for deleted paths when include_deleted true
# REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH — include_renamed for rename/copy paths in commit scopes
# REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH — commit_snapshot only for :specific_commit
# REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH — commit_snapshot + :commit_range → UnsupportedSearchRunOptionError
class GitCommitRangeScopeTest < Minitest::Test
  def setup
    @__warn_verbose = $VERBOSE
    $VERBOSE = nil
    skip "git not available" unless git_available?
  end

  def teardown
    $VERBOSE = @__warn_verbose if instance_variable_defined?(:@__warn_verbose)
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

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_scope_union_of_paths_touched_in_range_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "a\n")
      assert system("git", "-C", tmpdir, "add", "app.rb"), "git add app"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git commit c1"
      assert system("git", "-C", tmpdir, "branch", "-M", "main"), "branch main"
      assert system("git", "-C", tmpdir, "checkout", "-b", "feature", "-q"), "checkout feature"

      File.write(File.join(tmpdir, "config.yml"), "b\n")
      assert system("git", "-C", tmpdir, "add", "config.yml"), "git add config"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git commit c2"

      File.write(File.join(tmpdir, "app.rb"), "a\nx\n")
      assert system("git", "-C", tmpdir, "add", "app.rb"), "git add app2"
      assert system("git", "-C", tmpdir, "commit", "-m", "c3", "--no-verify", "-q"), "git commit c3"

      assert system("git", "-C", tmpdir, "checkout", "main", "-q"), "checkout main"
      File.write(File.join(tmpdir, "other.rb"), "only_on_main\n")
      assert system("git", "-C", tmpdir, "add", "other.rb"), "git add other"
      assert system("git", "-C", tmpdir, "commit", "-m", "main_only", "--no-verify", "-q"), "git commit main"
      # Traverse from a checkout where range-touched files exist (config.yml is not on main's tree).
      assert system("git", "-C", tmpdir, "checkout", "feature", "-q"), "checkout feature"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :commit_range,
        commit_range: "main..feature"
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal %w[app.rb config.yml], paths.sort
    end
  end

  # Procedure: GIT_COMMIT_RANGE_RELATIVE_PATHS_SET — BUILD cmd; IF commit_range string starts_with "-" THEN APPEND -- THEN APPEND range ([IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] essence_pseudocode).
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # Validates: OUTPUT/effect — git argv after `--name-status` is `--` then stripped rev when the range is a leading-dash rev (e.g. -3..HEAD) possibly surrounded by whitespace; STRIP must run before the leading-dash test so `--` disambiguates git options ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
  def test_GIT_COMMIT_RANGE_RELATIVE_PATHS_SET_strips_commit_range_before_leading_dash_hyphen_disambiguation_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      captured_cmd = capture_git_log_argv_during do
        Treegrep::SearchRoot.send(:git_commit_range_relative_paths_set!, effective, "  -3..HEAD  ")
      end

      assert captured_cmd, "expected stub to intercept git log --name-status"
      idx = captured_cmd.index("--name-status")
      assert idx, "expected argv to include --name-status: #{captured_cmd.inspect}"
      assert_equal "--", captured_cmd[idx + 1],
                   "GIT_COMMIT_RANGE_RELATIVE_PATHS_SET must STRIP before leading-dash check so argv is --name-status, --, -3..HEAD (IMPL pseudocode)"
      assert_equal "-3..HEAD", captured_cmd[idx + 2]
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_scope_invalid_range_raises_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      bad = "bad..range_#{Time.now.to_i}_#{Process.pid}"
      err = assert_raises(Treegrep::SearchRun::InvalidGitCommitRangeError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          git_scope: :commit_range,
          commit_range: bad
        ) { |_p| flunk "should not yield" }
      end
      assert_operator err.message.to_s.strip.length, :>, 0
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_scope_excludes_deleted_in_range_when_include_deleted_false_REQ_TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      base = `git -C #{tmpdir} rev-parse HEAD`.strip
      File.write(File.join(tmpdir, "old.rb"), "o\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "old.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      tip = `git -C #{tmpdir} rev-parse HEAD`.strip
      assert system("git", "-C", tmpdir, "checkout", "HEAD~1", "-q"), "checkout parent"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :commit_range,
        commit_range: "#{base}..#{tip}",
        include_deleted: false
      ) { |p| paths << File.basename(p) }
      assert_equal [], paths
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_scope_includes_deleted_in_range_when_include_deleted_true_REQ_TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      base = `git -C #{tmpdir} rev-parse HEAD`.strip
      File.write(File.join(tmpdir, "old.rb"), "o\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "old.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      tip = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :commit_range,
        commit_range: "#{base}..#{tip}",
        include_deleted: true
      ) { |p| paths << File.basename(p) }
      assert_equal %w[old.rb], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_include_deleted_filename_match_deleted_path_at_tip_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      base = `git -C #{tmpdir} rev-parse HEAD`.strip
      File.write(File.join(tmpdir, "old.rb"), "o\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "old.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      tip = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      hits = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "old", "",
        git_scope: :commit_range,
        commit_range: "#{base}..#{tip}",
        include_deleted: true,
        filename_match_options: { regex: false, smart_case: false },
        content_match_options: { regex: false, smart_case: false }
      ) { |p| hits << File.basename(p) }
      assert_equal %w[old.rb], hits.sort
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_scope_rename_in_range_includes_old_and_new_by_default_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      base = `git -C #{tmpdir} rev-parse HEAD`.strip
      File.write(File.join(tmpdir, "old.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "old.rb"), "git add old"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "mv", "old.rb", "new.rb"), "git mv"
      assert system("git", "-C", tmpdir, "commit", "-m", "rename", "--no-verify", "-q"), "git rename"
      tip = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :commit_range,
        commit_range: "#{base}..#{tip}"
      ) { |p| paths << File.basename(p) }
      assert_equal %w[new.rb old.rb], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  def test_commit_range_commit_snapshot_raises_unsupported_search_run_option_REQ_TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"
      assert system("git", "-C", tmpdir, "branch", "-M", "main"), "branch main"
      assert system("git", "-C", tmpdir, "checkout", "-b", "feature", "-q"), "branch feature"
      File.write(File.join(tmpdir, "y.rb"), "y\n")
      assert system("git", "-C", tmpdir, "add", "y.rb"), "git add y"
      assert system("git", "-C", tmpdir, "commit", "-m", "on feature", "--no-verify", "-q"), "git commit feature"

      effective = File.realpath(tmpdir)
      assert system("git", "-C", tmpdir, "checkout", "main", "-q"), "checkout main"

      err = assert_raises(Treegrep::SearchRun::UnsupportedSearchRunOptionError) do
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "", "x",
          git_scope: :commit_range,
          commit_range: "main..feature",
          history_content_source: :commit_snapshot,
          content_match_options: { regex: false, smart_case: false },
          filename_match_options: { regex: false, smart_case: false }
        ) { |_p| flunk "should not yield" }
      end
      assert_match(/not supported/i, err.message)
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  def test_commit_range_scope_non_git_root_raises_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          git_scope: :commit_range,
          commit_range: "main..feature"
        ) { |_p| flunk "should not yield" }
      end
      assert_match(/not a git repository/i, err.message)
    end
  end

  private

  # DEBUG: isolate Open3 stub for `git log --name-status` so real git (rev-parse / GIT_REPOSITORY_TOPLEVEL, etc.) still runs ([IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
  def capture_git_log_argv_during
    captured = nil
    success_st = git_success_status_stub
    orig = Open3.method(:capture3)
    Open3.define_singleton_method(:capture3) do |env, *cmd|
      if cmd.include?("log") && cmd.include?("--name-status")
        captured = cmd
        ["", "", success_st]
      else
        orig.call(env, *cmd)
      end
    end
    yield
    captured
  ensure
    Open3.define_singleton_method(:capture3, orig)
  end

  def git_success_status_stub
    @git_success_status_stub ||= Object.new.tap do |o|
      o.define_singleton_method(:success?) { true }
    end
  end
end
