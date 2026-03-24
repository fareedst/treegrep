# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND — optional modified mtime lower bound during traversal
class SearchRootModifiedTimeLowerBoundTest < Minitest::Test
  def setup
    @__warn_verbose = $VERBOSE
    $VERBOSE = nil
    @__tz_was = ENV.fetch("TZ", nil)
    ENV["TZ"] = "UTC"
  end

  def teardown
    $VERBOSE = @__warn_verbose if instance_variable_defined?(:@__warn_verbose)
    if @__tz_was
      ENV["TZ"] = @__tz_was
    else
      ENV.delete("TZ")
    end
  end

  # DEBUG: isolate simulated mtime failure without chmod (CI / sandbox friendly).
  def with_file_mtime_denied_for_basename(basename)
    real_mtime = File.method(:mtime)
    File.singleton_class.send(:define_method, :mtime) do |path|
      raise Errno::EACCES, "deny mtime" if File.basename(path.to_s) == basename

      real_mtime.call(path)
    end
    yield
  ensure
    File.singleton_class.send(:define_method, :mtime, real_mtime)
  end

  # Shared fixture: lower bound active; zzz_good.txt eligible; aaa_secret.txt old mtime; File.mtime EACCES on secret only.
  # Token set aligned with TRAVERSE_FILE_TIME_GATE / TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP (SILENT IMPL essence_pseudocode).
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  def with_lower_bound_traverse_under_mtime_eacces_on_secret
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      good = File.join(tmpdir, "zzz_good.txt")
      secret = File.join(tmpdir, "aaa_secret.txt")
      File.write(good, "g")
      File.write(secret, "s")
      t_ok = Time.utc(2027, 1, 1, 0, 0, 0)
      File.utime(t_ok, t_ok, good)
      File.utime(Time.utc(2020, 1, 1), Time.utc(2020, 1, 1), secret)
      with_file_mtime_denied_for_basename("aaa_secret.txt") do
        yield Treegrep::SearchRoot.effective_search_root("", process_cwd)
      end
    end
  end

  # Group: PROCEDURE TRAVERSE_FILE_TIME_GATE — time metadata EACCES + :warn_and_continue (APPEND unreadable_skipped)
  # Token set/order matches [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] essence_pseudocode TRAVERSE_FILE_TIME_GATE block comment (same members as SILENT traverse block).
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: Exercises lower mtime gate + warn_and_continue on mtime EACCES; APPEND secret path to unreadable_skipped per pseudo OUTPUT.
  def test_modified_lower_bound_warn_continue_skips_unreadable_mtime_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    with_lower_bound_traverse_under_mtime_eacces_on_secret do |effective|
      skipped = []
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2026, 1, 1),
        time_field: :modified,
        permission_behavior: :warn_and_continue,
        unreadable_skipped: skipped
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("zzz_good.txt")
      assert(skipped.any? { |p| File.basename(p.to_s) == "aaa_secret.txt" })
    end
  end

  # Group: PROCEDURE TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP — time metadata EACCES + :silent_skip
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: Pseudo OUTPUT — on EACCES reading mtime with permission_behavior :silent_skip, SKIP file without APPEND to unreadable_skipped; eligible files still yield (closed lower bound unchanged).
  def test_traverse_file_time_gate_silent_skip_skips_unreadable_mtime_without_appending_REQ_TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
    with_lower_bound_traverse_under_mtime_eacces_on_secret do |effective|
      skipped = []
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2026, 1, 1),
        time_field: :modified,
        permission_behavior: :silent_skip,
        unreadable_skipped: skipped
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size, "OUTPUT: only readable mtime file yields"
      assert paths.first.end_with?("zzz_good.txt")
      assert skipped.empty?, "OUTPUT: silent_skip must not APPEND on time-metadata EACCES (unreadable_skipped stays empty)"
    end
  end

  # Group: PROCEDURE TRAVERSE_FILE_TIME_GATE — time metadata EACCES + permission_behavior :fail (alias → :fail_fast; else RAISE)
  # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: Validates essence CATCH on file_time_for_search_bounds! — when READ_PERMISSION_FAILURE_SOFT? is false, re-raise EACCES/EPERM and abort; unreadable_skipped must not APPEND ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] TRAVERSE_FILE_TIME_GATE; :fail via [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
  # S09.SYNC — LIST_DIRECTORY_ERRORS / DIRECTORY_CHILD_NAMES_OR_NIL token line matches lib + IMPL-EXPLICIT_SEARCH_ROOT essence ([IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
  def test_traverse_file_time_gate_fail_raises_on_unreadable_mtime_REQ_TREEGREP_PERMISSION_FAIL_TEXT_MATCH
    with_lower_bound_traverse_under_mtime_eacces_on_secret do |effective|
      skipped = []
      ex = assert_raises(Errno::EACCES, Errno::EPERM) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          after_time: Time.utc(2026, 1, 1),
          time_field: :modified,
          permission_behavior: :fail,
          unreadable_skipped: skipped
        ) { |_| }
      end
      assert_match(/deny mtime|Permission denied/i, ex.message)
      assert skipped.empty?, "OUTPUT: strict policy must not APPEND on time-metadata EACCES before abort"
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: REQ example — old before 2026-01-01, new after; bound 2026-01-01 + time_field :modified → only new.txt.
  def test_after_time_modified_keeps_new_excludes_old_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      old_path = File.join(tmpdir, "old.txt")
      new_path = File.join(tmpdir, "new.txt")
      File.write(old_path, "o")
      File.write(new_path, "n")
      t_before = Time.utc(2025, 6, 15, 0, 0, 0)
      t_after = Time.utc(2026, 6, 1, 0, 0, 0)
      File.utime(t_before, t_before, old_path)
      File.utime(t_after, t_after, new_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      bound = Date.new(2026, 1, 1)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: bound,
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("new.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: REQ boundary — mtime exactly equal to lower bound is still yielded.
  def test_file_modified_exactly_at_lower_bound_is_included_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "edge.txt")
      File.write(path, "x")
      bound = Time.utc(2026, 3, 1, 8, 30, 0)
      File.utime(bound, bound, path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: bound,
        time_field: :modified
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("edge.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: after_time without time_field :modified does not filter (time_field not active for mtime).
  def test_after_time_without_modified_time_field_does_not_filter_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      old_path = File.join(tmpdir, "old.txt")
      File.write(old_path, "o")
      File.utime(Time.utc(2020, 1, 1), Time.utc(2020, 1, 1), old_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2025, 1, 1),
        time_field: :access
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Validated traverse forwards after_time and time_field.
  def test_traverse_after_validate_honors_modified_lower_bound_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      skip_path = File.join(tmpdir, "skip.txt")
      keep_path = File.join(tmpdir, "keep.txt")
      File.write(skip_path, "s")
      File.write(keep_path, "k")
      File.utime(Time.utc(2024, 1, 1), Time.utc(2024, 1, 1), skip_path)
      File.utime(Time.utc(2027, 1, 1), Time.utc(2027, 1, 1), keep_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".txt", "",
        after_time: Time.utc(2026, 1, 1),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("keep.txt")
    end
  end
end
