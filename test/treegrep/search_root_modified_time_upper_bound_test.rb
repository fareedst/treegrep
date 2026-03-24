# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND — optional modified mtime upper bound during traversal
class SearchRootModifiedTimeUpperBoundTest < Minitest::Test
  # DEBUG: isolate simulated mtime ENOTSUP without platform support (propagate vs CreatedTimeUnavailableError).
  def with_file_mtime_enotsup_for_basename(basename)
    real_mtime = File.method(:mtime)
    File.singleton_class.send(:define_method, :mtime) do |path|
      raise Errno::ENOTSUP, "stub mtime enotsup" if File.basename(path.to_s) == basename

      real_mtime.call(path)
    end
    yield
  ensure
    File.singleton_class.send(:define_method, :mtime, real_mtime)
  end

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

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: REQ example — old before 2026-01-01, new after; before_time 2026-01-01 + time_field :modified → only old.txt (coerce via DATE_ONLY :upper).
  def test_before_time_modified_keeps_old_excludes_new_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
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
        before_time: bound,
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("old.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: REQ boundary — mtime exactly equal to upper bound is still yielded (coerce via DATE_ONLY :upper).
  def test_file_modified_exactly_at_upper_bound_is_included_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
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
        before_time: bound,
        time_field: :modified
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("edge.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: before_time without time_field :modified does not filter.
  def test_before_time_without_modified_time_field_does_not_filter_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      new_path = File.join(tmpdir, "new.txt")
      File.write(new_path, "n")
      File.utime(Time.utc(2030, 1, 1), Time.utc(2030, 1, 1), new_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: Time.utc(2025, 1, 1),
        time_field: :access
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # function modified_time_upper_bound_time(before_time, time_field)
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: Same token set as IMPL procedure block — inactive branch returns nil before coerce; active branch would CALL coerce_time_bound → DATE_ONLY :upper (not exercised here).
  def test_modified_time_upper_bound_time_returns_nil_when_time_field_nil_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    assert_nil Treegrep::SearchRoot.send(:modified_time_upper_bound_time, Time.utc(2025, 1, 1), nil)
    assert_nil Treegrep::SearchRoot.send(:modified_time_upper_bound_time, Date.new(2026, 1, 1), nil)
  end

  # function traverse_for_search file branch — upper_bound nil (default time_field nil)
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: Aligns with UPPER traverse fragment in IMPL — helper yields upper_bound nil so `if lower_bound || upper_bound` is false; no mtime upper gate; same traverse entry lists LOWER/CREATED/DATE_ONLY as lib/treegrep/search_root.rb TRAVERSE_FOR_SEARCH block.
  def test_before_time_only_kwarg_omitted_time_field_does_not_apply_modified_upper_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "future.txt")
      File.write(path, "x")
      File.utime(Time.utc(2030, 1, 1), Time.utc(2030, 1, 1), path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: Time.utc(2025, 1, 1)
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("future.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Validated traverse forwards before_time and time_field (upper bound coerced via DATE_ONLY :upper).
  def test_traverse_after_validate_honors_modified_upper_bound_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      keep_path = File.join(tmpdir, "keep.txt")
      skip_path = File.join(tmpdir, "skip.txt")
      File.write(keep_path, "k")
      File.write(skip_path, "s")
      File.utime(Time.utc(2024, 1, 1), Time.utc(2024, 1, 1), keep_path)
      File.utime(Time.utc(2027, 1, 1), Time.utc(2027, 1, 1), skip_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".txt", "",
        before_time: Time.utc(2026, 1, 1),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("keep.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: traverse file branch — t = file_time_for_search_bounds! with time_field :modified uses File.mtime;
  # ON non-permission failure from mtime, error must propagate (IMPL essence: not remapped to CreatedTimeUnavailableError).
  # Procedure: traverse_for_search file branch (mtime gates) — RED expects Errno::ENOTSUP from mtime to surface.
  def test_modified_upper_traverse_propagates_mtime_enotsup_from_file_time_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      weird_path = File.join(tmpdir, "weird.txt")
      File.write(weird_path, "w")
      t = Time.utc(2025, 1, 1)
      File.utime(t, t, weird_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      with_file_mtime_enotsup_for_basename("weird.txt") do
        assert_raises(Errno::ENOTSUP) do
          Treegrep::SearchRoot.traverse_for_search(
            effective,
            before_time: Time.utc(2026, 1, 1),
            time_field: :modified
          ) { |_p| flunk "traverse must not yield when mtime raises ENOTSUP" }
        end
      end
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: Both bounds with time_field :modified — closed window after coerce (DATE_ONLY) and range pre-check (RANGE).
  def test_after_and_before_modified_window_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      low_path = File.join(tmpdir, "low.txt")
      mid_path = File.join(tmpdir, "mid.txt")
      high_path = File.join(tmpdir, "high.txt")
      [low_path, mid_path, high_path].each { |p| File.write(p, "x") }
      File.utime(Time.utc(2025, 1, 1), Time.utc(2025, 1, 1), low_path)
      File.utime(Time.utc(2026, 6, 1), Time.utc(2026, 6, 1), mid_path)
      File.utime(Time.utc(2028, 1, 1), Time.utc(2028, 1, 1), high_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2026, 1, 1),
        before_time: Time.utc(2027, 1, 1),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("mid.txt")
    end
  end
end
