# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_match"

# Composition bindings (Phase G [PROC-IMPL_CODE_TEST_SYNC]):
# - count_matching_paths_after_validating_queries → each_matching_path_after_validating_queries with identical **kwargs (COUNT_MATCHING_TO_EACH_MATCHING_KWARGS_FORWARD; [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH])
# - traverse_for_search_after_validating_queries → SearchRun.validate_search_run_queries! → traverse_for_search (VALIDATED_TRAVERSE_THIN_WRAPPER)
# - VALIDATED_TRAVERSE_THIN_WRAPPER forwards min_depth / max_depth unchanged ([IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH])
# - VALIDATED_TRAVERSE_THIN_WRAPPER forwards include_extensions / exclude_extensions unchanged ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH])
# - VALIDATED_TRAVERSE_THIN_WRAPPER forwards include_hidden unchanged ([IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH])
# - EACH_MATCHING_PATH_WITH_PERMISSION forwards include_extensions / exclude_extensions into traverse_for_search (same IMPL trio)
# - traverse_for_search → SearchRun.validate_permission_behavior! at entry (TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE)
# - traverse_for_search → SearchRun.validate_git_scope! at entry (TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE; [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [PROC-IMPL_CODE_TEST_SYNC] Phase G)
# - traverse_for_search → each_commit_scope_path_missing_from_worktree with lower_bound/upper_bound (TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS; [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [PROC-IMPL_CODE_TEST_SYNC] Phase G)
# - traverse_for_search → search_find_each → directory_child_names_or_nil (LIST_DIRECTORY_ERRORS / DIRECTORY_CHILD_NAMES_OR_NIL; [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT])
# - traverse_for_search → ensure_created_time_supported_if_needed! before closed-range validate and Find (TRAVERSE_FOR_SEARCH_ENSURE_CREATED)
# - each_matching_path_after_validating_queries → SearchRun.match_transport_for_each_matching_path → traverse_for_search(permission_behavior: perm, unreadable_skipped: skipped) (EACH_MATCHING_PATH_WITH_PERMISSION)
# - EACH_MATCHING_BINDING_HISTORY_TRANSPORT: match_transport return tuple → path_matches_search_run?(history_content_source: history_content_for_match, commit_snapshot_ref: snapshot_ref, content_git_anchor_root: effective_root) ([IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH])
# - after EACH_MATCHING_PATH_WITH_PERMISSION, same unreadable_skipped Array may be passed to SearchRun.format_text_search_output(unreadable_skipped:) with listing_lines from yields (plain-text pipeline binding FORMAT_TEXT_SEARCH_OUTPUT → FORMAT_UNREADABLE_FILE_WARNINGS)
# - SearchRun.collect_filename_only_text_listing_lines / collect_filename_only_match_records / collect_content_match_hit_records → each_matching_path_after_validating_queries with **kw excluding :absolute_paths (COLLECTOR_STRIP_ABSOLUTE_PATHS_KWARG; [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH])
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
class SearchRunSearchRootValidateTraverseCompositionTest < Minitest::Test
  def setup
    super
    @__warn_verbose = $VERBOSE
    $VERBOSE = nil
  end

  def teardown
    $VERBOSE = @__warn_verbose if instance_variable_defined?(:@__warn_verbose)
    super
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Trigger validated traverse after EFFECTIVE_SEARCH_ROOT + ATTACH; both queries inactive → validate raises EmptySearchQueriesError;
  # TRAVERSE_FOR_SEARCH callback must not run (Find.find not reached for match_callback; Phase G, no UI).
  def test_validated_traverse_both_queries_inactive_raises_before_callback_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "orphan.txt"), "body")
      run_summary = {}
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)

      collected = []
      yielded = false
      assert_raises(Treegrep::SearchRun::EmptySearchQueriesError) do
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, "", "") do |path|
          yielded = true
          collected << path
        end
      end
      refute yielded, "callback must not run when validate aborts before traverse"
      assert_empty collected
      assert_equal process_cwd.to_s, run_summary["effective_search_root"]
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Name query active, content inactive — validate no-op; traverse yields files (same binding, success path).
  def test_validated_traverse_name_only_active_invokes_callback_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "alpha.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, "alpha", "") do |path|
        collected << path if path.end_with?("alpha.txt")
      end
      assert_equal 1, collected.size, "expected traverse callback after successful validate"
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Content query active, file-name inactive — validate passes; traversal runs for downstream content match (Phase G).
  def test_validated_traverse_content_only_active_invokes_callback_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "data.txt"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective, "", "needle") do |path|
        collected << path if path.end_with?("data.txt")
      end
      assert_equal 1, collected.size
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: TRAVERSE_FOR_SEARCH_ENSURE_CREATED — traverse_for_search invokes ensure_created_time_supported_if_needed! with
  #      File.expand_path(effective_root), time_field, after_time, before_time after depth/extension normalization;
  #      assert trigger → unit called → arguments (Phase G; no UI).
  def test_traverse_for_search_delegates_to_ensure_created_with_root_and_time_kwargs_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      after = Time.utc(2020, 1, 1, 12, 0, 0)
      before = Time.utc(2021, 6, 1, 0, 0, 0)
      expanded = File.expand_path(effective.to_s)
      captured = nil
      sc = Treegrep::SearchRoot.singleton_class
      im = sc.instance_method(:ensure_created_time_supported_if_needed!)
      sc.define_method(:ensure_created_time_supported_if_needed!) do |*args|
        captured = args
        im.bind_call(Treegrep::SearchRoot, *args)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          after_time: after,
          before_time: before,
          time_field: :created
        ) { |_| }
      ensure
        sc.define_method(:ensure_created_time_supported_if_needed!, im)
      end
      assert_equal [expanded, :created, after, before], captured
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # [PROC-IMPL_CODE_TEST_SYNC]
  # How: Phase G — traverse_for_search → search_find_each → DIRECTORY_CHILD_NAMES_OR_NIL (LIST_DIRECTORY_ERRORS);
  #      wrap helper to record (dir_path, encoding, ignore_error); traverse must complete and list x.txt; assert at least one call
  #      for the search root directory with ignore_error true and filesystem encoding (trigger → unit → args → effect; no UI).
  def test_traverse_for_search_wires_search_find_each_to_directory_child_names_or_nil_REQ_TREEGREP_EXPLICIT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      calls = []
      sc = Treegrep::SearchRoot.singleton_class
      im = sc.instance_method(:directory_child_names_or_nil)
      sc.define_method(:directory_child_names_or_nil) do |dir_path, encoding, ignore_error|
        calls << [dir_path.to_s, encoding, ignore_error]
        im.bind_call(Treegrep::SearchRoot, dir_path, encoding, ignore_error)
      end
      paths = []
      begin
        Treegrep::SearchRoot.traverse_for_search(effective) { |p| paths << p if p.end_with?("x.txt") }
      ensure
        sc.define_method(:directory_child_names_or_nil, im)
      end
      assert_equal 1, paths.size, "traverse must yield file under root when listing wiring works"
      fs_enc = Encoding.find("filesystem")
      hit = calls.find do |d, enc, ign|
        ign == true && enc == fs_enc && File.directory?(d) && File.realpath(d) == effective
      end
      refute_nil hit, "expected directory_child_names_or_nil for search root with ignore_error true and filesystem encoding"
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — inner traverse_for_search receives time_field :created and the same after_time/before_time as the validated entrypoint (Phase G; no UI).
  def test_validated_traverse_forwards_created_time_kwargs_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "needle.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      after = Time.utc(2024, 6, 1, 12, 0, 0)
      before = Time.utc(2025, 1, 1, 0, 0, 0)
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.dup
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "needle", "",
          after_time: after,
          before_time: before,
          time_field: :created
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal after, captured[:after_time]
      assert_equal before, captured[:before_time]
      assert_equal :created, captured[:time_field]
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — after validate_search_run_queries!, inner traverse_for_search receives the same min_depth and max_depth as the entrypoint (Phase G trigger → kwargs → traverse; no UI).
  def test_validated_traverse_forwards_min_max_depth_kwargs_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.dup
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "a", "",
          min_depth: 1,
          max_depth: 3
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal 1, captured[:min_depth]
      assert_equal 3, captured[:max_depth]
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — after validate_search_run_queries!, inner traverse_for_search receives the same include_extensions and exclude_extensions (Phase G trigger → kwargs → traverse; no UI).
  def test_validated_traverse_forwards_include_exclude_extension_kwargs_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.dup
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "a", "",
          include_extensions: %w[.rb .js],
          exclude_extensions: %w[.bak]
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal %w[.rb .js], captured[:include_extensions]
      assert_equal %w[.bak], captured[:exclude_extensions]
    end
  end

  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — after validate_search_run_queries!, inner traverse_for_search receives the same include_hidden as the entrypoint (Phase G trigger → kwargs → traverse; no UI).
  def test_validated_traverse_forwards_include_hidden_kwarg_REQ_TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.dup
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "a", "",
          include_hidden: true
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal true, captured[:include_hidden]
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: EACH_MATCHING_PATH — after validate + match_transport, traverse_for_search receives caller include_extensions and exclude_extensions unchanged (Phase G; no UI).
  def test_each_matching_path_forwards_include_exclude_extensions_to_traverse_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "hit.rb"), "needle")
      File.write(File.join(tmpdir, "hit.py"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.slice(:include_extensions, :exclude_extensions)
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "hit", "needle",
          include_extensions: %w[.rb],
          exclude_extensions: %w[.tmp],
          permission_behavior: :silent_skip
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal %w[.rb], captured[:include_extensions]
      assert_equal %w[.tmp], captured[:exclude_extensions]
    end
  end

  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE — traverse_for_search forwards caller permission_behavior into SearchRun.validate_permission_behavior! before Find; assert delegation (no UI).
  def test_traverse_for_search_delegates_permission_behavior_to_search_run_validate_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      seen = []
      orig = Treegrep::SearchRun.method(:validate_permission_behavior!)
      Treegrep::SearchRun.define_singleton_method(:validate_permission_behavior!) do |pb|
        seen << pb
        orig.call(pb)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search(effective, permission_behavior: :silent_skip) { |_| }
      ensure
        Treegrep::SearchRun.define_singleton_method(:validate_permission_behavior!, orig)
      end
      assert_equal [:silent_skip], seen
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — traverse_for_search forwards git_scope, commit_ref, commit_range
  #      to SearchRun.validate_git_scope!; assert trigger → unit called → arguments (Phase G; :untracked path [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]; no UI).
  def test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_REQ_TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      assert_traverse_records_validate_git_scope_kwarg(File.realpath(tmpdir), :untracked)
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — same binding as untracked composition test; assert trigger → validate_git_scope!
  #      with git_scope :staged and kwargs (Phase G; [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]; no UI).
  def test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_staged_REQ_TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      assert_traverse_records_validate_git_scope_kwarg(File.realpath(tmpdir), :staged)
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — same binding as staged composition test; assert trigger → validate_git_scope!
  #      with git_scope :modified_unstaged and kwargs (Phase G; [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]; no UI).
  def test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_modified_unstaged_REQ_TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      assert_traverse_records_validate_git_scope_kwarg(File.realpath(tmpdir), :modified_unstaged)
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — same binding as modified_unstaged composition test; assert trigger → validate_git_scope!
  #      with git_scope :staged_and_modified and kwargs (Phase G; [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH]; no UI).
  # Validates pseudo-code OUTPUT: SearchRun.validate_git_scope!(git_scope, commit_ref: nil, commit_range: nil) before walk ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] PROCEDURE TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE).
  def test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_staged_and_modified_REQ_TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      assert_traverse_records_validate_git_scope_kwarg(File.realpath(tmpdir), :staged_and_modified)
    end
  end

  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — traverse_for_search forwards git_scope :specific_commit, commit_ref, and nil commit_range
  #      to SearchRun.validate_git_scope! (same entry as other git_scope values in search_root.rb); assert [[:specific_commit, ref, nil]] recorded;
  #      then NotAGitRepositoryError from git path setup (Phase G; no UI).
  def test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_specific_commit_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      ref = "deadbeefdeadbeefdeadbeefdeadbeefdeadbeef"
      seen = []
      orig = Treegrep::SearchRun.method(:validate_git_scope!)
      Treegrep::SearchRun.define_singleton_method(:validate_git_scope!) do |gs, commit_ref: nil, commit_range: nil|
        seen << [gs, commit_ref, commit_range]
        orig.call(gs, commit_ref: commit_ref, commit_range: commit_range)
      end
      begin
        assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
          Treegrep::SearchRoot.traverse_for_search(
            effective,
            git_scope: :specific_commit,
            commit_ref: ref
          ) { |_| }
        end
      ensure
        Treegrep::SearchRun.define_singleton_method(:validate_git_scope!, orig)
      end
      assert_equal [[:specific_commit, ref, nil]], seen
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — traverse_for_search forwards git_scope :commit_range, nil commit_ref, and commit_range string
  #      to SearchRun.validate_git_scope! (same entry as specific_commit; Phase G trigger → kwargs; no UI).
  def test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_commit_range_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      range = "main..feature"
      seen = []
      orig = Treegrep::SearchRun.method(:validate_git_scope!)
      Treegrep::SearchRun.define_singleton_method(:validate_git_scope!) do |gs, commit_ref: nil, commit_range: nil|
        seen << [gs, commit_ref, commit_range]
        orig.call(gs, commit_ref: commit_ref, commit_range: commit_range)
      end
      begin
        assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
          Treegrep::SearchRoot.traverse_for_search(
            effective,
            git_scope: :commit_range,
            commit_range: range
          ) { |_| }
        end
      ensure
        Treegrep::SearchRun.define_singleton_method(:validate_git_scope!, orig)
      end
      assert_equal [[:commit_range, nil, range]], seen
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH — after TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE, :commit_range branch calls GIT_COMMIT_RANGE_RELATIVE_PATHS_SET(root, STRIP(commit_range), ...) ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] PROCEDURE TRAVERSE_FOR_SEARCH); assert stub sees stripped commit_range (Phase G; no UI).
  def test_traverse_for_search_passes_stripped_commit_range_to_git_commit_range_relative_paths_set_REQ_TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
    skip "git not available" unless git_available_for_composition?

    Dir.mktmpdir do |tmpdir|
      init_git_repo_for_composition!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      captured = :not_called
      orig = Treegrep::SearchRoot.method(:git_commit_range_relative_paths_set!)
      Treegrep::SearchRoot.define_singleton_method(:git_commit_range_relative_paths_set!) do |search_root_expanded, commit_range, include_deleted: false, include_renamed: true|
        captured = commit_range
        orig.call(search_root_expanded, commit_range, include_deleted: include_deleted, include_renamed: include_renamed)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          git_scope: :commit_range,
          commit_range: "  HEAD~0..HEAD  "
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:git_commit_range_relative_paths_set!, orig)
      end

      assert_equal "HEAD~0..HEAD", captured
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: Phase G — TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS: stub each_commit_scope_path_missing_from_worktree to record
  #      lower_bound and upper_bound; traverse_for_search(:specific_commit, include_deleted: true, after_time, before_time, time_field: :modified)
  #      must pass the same normalized bounds as modified_time_lower_bound_time / modified_time_upper_bound_time (trigger → callee → args; no UI).
  def test_traverse_for_search_passes_modified_time_bounds_to_each_commit_scope_path_missing_from_worktree_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
    skip "git not available" unless git_available_for_composition?

    Dir.mktmpdir do |tmpdir|
      init_git_repo_for_composition!(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x\n")
      assert system("git", "-C", tmpdir, "add", "x.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"
      head = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      after = Time.utc(2020, 1, 1, 12, 0, 0)
      before = Time.utc(2030, 1, 1, 12, 0, 0)
      exp_lb = Treegrep::SearchRoot.send(:modified_time_lower_bound_time, after, :modified)
      exp_ub = Treegrep::SearchRoot.send(:modified_time_upper_bound_time, before, :modified)

      captured_lb = :not_called
      captured_ub = :not_called
      im = Treegrep::SearchRoot.method(:each_commit_scope_path_missing_from_worktree)
      Treegrep::SearchRoot.define_singleton_method(:each_commit_scope_path_missing_from_worktree) do |csp, gt, root, emit, foll, min_d, max_d, inc_e, exc_e, inc_h, lb, ub, &block|
        captured_lb = lb
        captured_ub = ub
        im.call(csp, gt, root, emit, foll, min_d, max_d, inc_e, exc_e, inc_h, lb, ub, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          git_scope: :specific_commit,
          commit_ref: head,
          include_deleted: true,
          after_time: after,
          before_time: before,
          time_field: :modified
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:each_commit_scope_path_missing_from_worktree, im)
      end

      assert_equal exp_lb, captured_lb
      assert_equal exp_ub, captured_ub
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — after validate_search_run_queries!, inner traverse_for_search receives the same
  #      git_scope, commit_ref, commit_range as the entrypoint (Phase G trigger → kwargs → traverse; no UI).
  #      Stub does not call real traverse (avoids git repo setup; binding test only).
  def test_validated_traverse_forwards_git_scope_and_commit_kwargs_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "needle.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |_effective_root, **kwargs, &_block|
        captured = kwargs.slice(:git_scope, :commit_ref, :commit_range)
        nil
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "needle", "",
          git_scope: :untracked,
          commit_ref: "abc",
          commit_range: "main..topic"
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal({ git_scope: :untracked, commit_ref: "abc", commit_range: "main..topic" }, captured)
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — validate_search_run_queries! then traverse_for_search; date-only after/before
  #      strings coerced then validate_modified_time_closed_range!; invalid range raises InvalidModifiedTimeRangeError with
  #      coerced-bound diagnostics before match_callback (Phase G; no UI).
  def test_validated_traverse_invalid_date_only_range_raises_with_diagnostics_REQ_TREEGREP_MODIFIED_TIME_RANGE
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidModifiedTimeRangeError) do
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "x", "",
          after_time: "2026-06-01",
          before_time: "2026-01-01",
          time_field: :modified
        ) { |_p| flunk "traverse should not run" }
      end
      assert_includes err.message, "2026-06-01"
      assert_includes err.message, "2026-01-01"
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: VALIDATED_TRAVERSE_THIN_WRAPPER — after validate_search_run_queries!, traverse_for_search receives the same after_time, before_time, time_field, permission_behavior, unreadable_skipped the caller passed (Phase G trigger → unit called → kwargs → traverse).
  def test_validated_traverse_forwards_time_and_permission_kwargs_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "needle.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      after = Time.utc(2024, 6, 1, 12, 0, 0)
      before = Time.utc(2025, 1, 1, 0, 0, 0)
      skipped = []
      captured = nil
      orig = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        captured = kwargs.dup
        orig.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "needle", "",
          after_time: after,
          before_time: before,
          time_field: :modified,
          permission_behavior: :warn_and_continue,
          unreadable_skipped: skipped
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig)
      end
      assert_equal after, captured[:after_time]
      assert_equal before, captured[:before_time]
      assert_equal :modified, captured[:time_field]
      assert_equal :warn_and_continue, captured[:permission_behavior]
      assert_same skipped, captured[:unreadable_skipped]
    end
  end

  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: EACH_MATCHING_PATH_WITH_PERMISSION — match_transport_for_each_matching_path receives caller kwargs; returned perm and skipped forwarded to traverse_for_search (warn_and_continue + nil skipped → mutable []); Phase G, no UI.
  def test_each_matching_path_forwards_match_transport_perm_and_skipped_to_traverse_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "hit.txt"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      mt_calls = []
      orig_mt = Treegrep::SearchRun.method(:match_transport_for_each_matching_path)
      Treegrep::SearchRun.define_singleton_method(:match_transport_for_each_matching_path) do |**kw|
        mt_calls << kw.dup
        orig_mt.call(**kw)
      end
      tr_kw = []
      orig_tr = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        tr_kw << kwargs.slice(:permission_behavior, :unreadable_skipped)
        orig_tr.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "hit", "needle",
          permission_behavior: :warn_and_continue,
          unreadable_skipped: nil
        ) { |_| }
      ensure
        Treegrep::SearchRun.define_singleton_method(:match_transport_for_each_matching_path, orig_mt)
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig_tr)
      end
      assert_equal 1, mt_calls.size
      assert_equal :warn_and_continue, mt_calls.first[:permission_behavior]
      assert_nil mt_calls.first[:unreadable_skipped]
      assert_equal 1, tr_kw.size
      assert_equal :warn_and_continue, tr_kw.first[:permission_behavior]
      assert tr_kw.first[:unreadable_skipped].is_a?(Array)
      assert_empty tr_kw.first[:unreadable_skipped]
    end
  end

  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Phase G — traverse fills unreadable_skipped; caller passes the same Array into FORMAT_TEXT_SEARCH_OUTPUT with listing_lines from yields; verifies skip list reaches format_unreadable_file_warnings path (no UI).
  def test_traverse_skipped_array_feeds_format_text_search_output_REQ_TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    skip "chmod-based unreadable file test requires Unix-like permissions" if Gem.win_platform?

    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      good = File.join(tmpdir, "good.txt")
      secret = File.join(tmpdir, "secret.txt")
      File.write(good, "hello world\n")
      File.write(secret, "secret body\n")
      File.chmod(0o000, secret)
      begin
        File.read(secret)
      rescue Errno::EACCES, Errno::EPERM
        # secret stays unreadable for traversal
      else
        File.chmod(0o644, secret) if File.exist?(secret)
        skip "chmod 0 did not make file unreadable (e.g. root)"
      end

      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      skipped = []
      listing = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, "", "hello",
        permission_behavior: :warn_and_continue,
        unreadable_skipped: skipped
      ) { |p| listing << p }

      assert_equal 1, listing.size
      assert_operator listing.first, :end_with?, "good.txt"
      assert_equal 1, skipped.size
      assert_operator skipped.first, :end_with?, "secret.txt"

      out = Treegrep::SearchRun.format_text_search_output(
        count_only: false,
        match_count: listing.size,
        listing_lines: listing,
        unreadable_skipped: skipped
      )
      assert_match(/good\.txt/, out)
      assert_match(/Warning:.*secret/i, out)
    ensure
      File.chmod(0o644, secret) if File.exist?(secret)
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: COUNT_MATCHING_TO_EACH_MATCHING_KWARGS_FORWARD — count_matching_paths_after_validating_queries invokes each_matching_path_after_validating_queries with the same max_results (and other kwargs) the caller passed; Phase G trigger → callee kwargs capture; no UI.
  def test_count_matching_paths_forwards_max_results_to_each_matching_after_validating_REQ_TREEGREP_COUNT_ONLY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = nil
      orig = Treegrep::SearchRoot.method(:each_matching_path_after_validating_queries)
      Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries) do |eff, fn, cq, **kw, &block|
        captured = kw.dup
        orig.call(eff, fn, cq, **kw, &block)
      end
      begin
        n = Treegrep::SearchRoot.count_matching_paths_after_validating_queries(
          effective, ".txt", "", max_results: 7, permission_behavior: :silent_skip
        )
        assert_operator n, :>=, 0
      ensure
        Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries, orig)
      end
      assert_equal 7, captured[:max_results]
      assert_equal :silent_skip, captured[:permission_behavior]
    end
  end

  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: EACH_MATCHING_PATH_WITH_PERMISSION — :silent_skip leaves unreadable_skipped nil through match_transport and into traverse_for_search (no allocation); Phase G, no UI.
  def test_each_matching_path_silent_skip_passes_nil_skipped_through_match_transport_to_traverse_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "hit.txt"), "needle")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      tr_kw = []
      orig_tr = Treegrep::SearchRoot.method(:traverse_for_search)
      Treegrep::SearchRoot.define_singleton_method(:traverse_for_search) do |effective_root, **kwargs, &block|
        tr_kw << kwargs.slice(:permission_behavior, :unreadable_skipped)
        orig_tr.call(effective_root, **kwargs, &block)
      end
      begin
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "hit", "needle",
          permission_behavior: :silent_skip,
          unreadable_skipped: nil
        ) { |_| }
      ensure
        Treegrep::SearchRoot.define_singleton_method(:traverse_for_search, orig_tr)
      end
      assert_equal 1, tr_kw.size
      assert_equal :silent_skip, tr_kw.first[:permission_behavior]
      assert_nil tr_kw.first[:unreadable_skipped]
    end
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  # How: COLLECTOR_STRIP_ABSOLUTE_PATHS_KWARG — wrap each_matching_path_after_validating_queries; trigger collect_filename_only_text_listing_lines(..., absolute_paths: true); assert kwargs passed to SearchRoot omit :absolute_paths; effect still yields listing (Phase G; no UI).
  def test_collect_filename_only_text_listing_lines_strips_absolute_paths_before_each_matching_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = []
      orig = Treegrep::SearchRoot.method(:each_matching_path_after_validating_queries)
      Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries) do |eff, fn, cq, **kw, &block|
        captured << kw.dup
        orig.call(eff, fn, cq, **kw, &block)
      end
      begin
        lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
          effective, "txt", "",
          filename_match_options: { regex: false, smart_case: false },
          absolute_paths: true
        )
        assert_equal 1, lines.size
        assert Pathname.new(lines.first).absolute?
      ensure
        Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries, orig)
      end
      refute_empty captured, "expected SearchRoot traversal"
      assert captured.all? { |kw| !kw.key?(:absolute_paths) },
             "SearchRoot must not receive :absolute_paths, saw: #{captured.map(&:keys)}"
    end
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # How: COLLECTOR_STRIP_ABSOLUTE_PATHS_KWARG — collect_filename_only_match_records(..., absolute_paths: true) → each_matching_path **kw without :absolute_paths; JSON path uses same collector (Phase G; no UI).
  def test_collect_filename_only_match_records_strips_absolute_paths_before_each_matching_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "b.rb"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = []
      orig = Treegrep::SearchRoot.method(:each_matching_path_after_validating_queries)
      Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries) do |eff, fn, cq, **kw, &block|
        captured << kw.dup
        orig.call(eff, fn, cq, **kw, &block)
      end
      begin
        recs = Treegrep::SearchRun.collect_filename_only_match_records(
          effective, "rb", "",
          filename_match_options: { regex: false, smart_case: false },
          absolute_paths: true
        )
        assert_equal 1, recs.size
        assert Pathname.new(recs.first["path"]).absolute?
      ensure
        Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries, orig)
      end
      refute_empty captured
      assert captured.all? { |kw| !kw.key?(:absolute_paths) },
             "SearchRoot must not receive :absolute_paths, saw: #{captured.map(&:keys)}"
    end
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: COLLECTOR_STRIP_ABSOLUTE_PATHS_KWARG — collect_content_match_hit_records(..., absolute_paths: true) → each_matching_path **kw without :absolute_paths; assert at least one traversal call omits flag (Phase G; no UI).
  def test_collect_content_match_hit_records_strips_absolute_paths_before_each_matching_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "c.txt"), "needle here\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      captured = []
      orig = Treegrep::SearchRoot.method(:each_matching_path_after_validating_queries)
      Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries) do |eff, fn, cq, **kw, &block|
        captured << kw.dup
        orig.call(eff, fn, cq, **kw, &block)
      end
      begin
        recs = Treegrep::SearchRun.collect_content_match_hit_records(
          effective, "", "needle",
          content_match_options: { regex: false, smart_case: false },
          absolute_paths: true
        )
        refute_empty recs
        assert Pathname.new(recs.first["path"]).absolute?
      ensure
        Treegrep::SearchRoot.define_singleton_method(:each_matching_path_after_validating_queries, orig)
      end
      refute_empty captured
      assert captured.all? { |kw| !kw.key?(:absolute_paths) },
             "SearchRoot must not receive :absolute_paths, saw: #{captured.map(&:keys)}"
    end
  end

  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: EACH_MATCHING_BINDING_HISTORY_TRANSPORT — git repo with one commit; each_matching_path_after_validating_queries calls real match_transport; stub PATH_MATCHES_SEARCH_RUN to record kwargs; assert history_content_source :commit_snapshot, commit_snapshot_ref == HEAD, content_git_anchor_root == effective_root (Phase G; no UI).
  def test_each_matching_path_wires_history_snapshot_from_match_transport_to_path_matches_REQ_TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
    skip "git not available" unless git_available_for_composition?

    Dir.mktmpdir do |tmpdir|
      init_git_repo_for_composition!(tmpdir)
      File.write(File.join(tmpdir, "hello.txt"), "needle\n")
      assert system("git", "-C", tmpdir, "add", "hello.txt"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "first", "--no-verify", "-q"), "git commit"
      head = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      pm_calls = []
      orig_pm = Treegrep::SearchMatch.method(:path_matches_search_run?)
      Treegrep::SearchMatch.define_singleton_method(:path_matches_search_run?) do |path, filename_query, content_query, match_logic: :and, filename_match_options: {}, content_match_options: {},
                                                                                 permission_behavior: :fail_fast, unreadable_skipped: nil, history_content_source: nil,
                                                                                 commit_snapshot_ref: nil, content_git_anchor_root: nil|
        pm_calls << {
          history_content_source: history_content_source,
          commit_snapshot_ref: commit_snapshot_ref,
          content_git_anchor_root: content_git_anchor_root,
          permission_behavior: permission_behavior,
          unreadable_skipped: unreadable_skipped
        }
        false
      end
      begin
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "hello", "needle",
          git_scope: :specific_commit,
          commit_ref: head,
          history_content_source: :commit_snapshot
        ) { |_| }
      ensure
        Treegrep::SearchMatch.define_singleton_method(:path_matches_search_run?, orig_pm)
      end

      refute_empty pm_calls, "expected at least one path_matches call during traverse"
      hit = pm_calls.find { |h| h[:history_content_source] == :commit_snapshot }
      refute_nil hit, "expected :commit_snapshot in history_content_source"
      assert_equal head, hit[:commit_snapshot_ref]
      assert_equal effective.to_s, hit[:content_git_anchor_root].to_s
      assert_equal :fail_fast, hit[:permission_behavior]
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — stub SearchRun.validate_git_scope! to record [git_scope, commit_ref, commit_range];
  #      run traverse_for_search(effective, git_scope:); expect NotAGitRepositoryError; assert [[scope, nil, nil]] recorded.
  #      Shared by :untracked / :staged / :modified_unstaged / :staged_and_modified delegation tests ([PROC-IMPL_CODE_TEST_SYNC] Phase G; same token line as lib/treegrep/search_root.rb traverse_for_search + hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH S09.SYNC).
  def assert_traverse_records_validate_git_scope_kwarg(effective, git_scope)
    seen = []
    orig = Treegrep::SearchRun.method(:validate_git_scope!)
    Treegrep::SearchRun.define_singleton_method(:validate_git_scope!) do |gs, commit_ref: nil, commit_range: nil|
      seen << [gs, commit_ref, commit_range]
      orig.call(gs, commit_ref: commit_ref, commit_range: commit_range)
    end
    begin
      assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(effective, git_scope: git_scope) { |_| }
      end
    ensure
      Treegrep::SearchRun.define_singleton_method(:validate_git_scope!, orig)
    end
    assert_equal [[git_scope, nil, nil]], seen
  end

  def git_available_for_composition?
    _o, _e, st = Open3.capture3("git", "--version")
    st.success?
  end

  def init_git_repo_for_composition!(root)
    assert system({ "GIT_TERMINAL_PROMPT" => "0" }, "git", "-C", root, "init", "-q"), "git init failed"
    assert system("git", "-C", root, "config", "user.email", "test@example.com"), "git config email"
    assert system("git", "-C", root, "config", "user.name", "test"), "git config name"
  end
end
