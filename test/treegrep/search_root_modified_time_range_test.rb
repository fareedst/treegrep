# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_MODIFIED_TIME_RANGE — closed modified-time range with validation
class SearchRootModifiedTimeRangeTest < Minitest::Test
  def setup
    @__tz_was = ENV.fetch("TZ", nil)
    ENV["TZ"] = "UTC"
  end

  def teardown
    if @__tz_was
      ENV["TZ"] = @__tz_was
    else
      ENV.delete("TZ")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: REQ example — a 2025-12-31, b 2026-01-10, c 2026-02-01; after 2026-01-01 before 2026-01-31 → only b.txt.
  def test_closed_range_example_only_b_eligible_REQ_TREEGREP_MODIFIED_TIME_RANGE
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a_path = File.join(tmpdir, "a.txt")
      b_path = File.join(tmpdir, "b.txt")
      c_path = File.join(tmpdir, "c.txt")
      File.write(a_path, "a")
      File.write(b_path, "b")
      File.write(c_path, "c")
      File.utime(Time.utc(2025, 12, 31, 12, 0, 0), Time.utc(2025, 12, 31, 12, 0, 0), a_path)
      File.utime(Time.utc(2026, 1, 10, 12, 0, 0), Time.utc(2026, 1, 10, 12, 0, 0), b_path)
      File.utime(Time.utc(2026, 2, 1, 12, 0, 0), Time.utc(2026, 2, 1, 12, 0, 0), c_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Date.new(2026, 1, 1),
        before_time: Date.new(2026, 1, 31),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("b.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # How: after_time bound after before_time bound → InvalidModifiedTimeRangeError before Find.
  def test_after_after_before_raises_invalid_modified_time_range_REQ_TREEGREP_MODIFIED_TIME_RANGE
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidModifiedTimeRangeError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          after_time: Time.utc(2026, 6, 1),
          before_time: Time.utc(2026, 1, 1),
          time_field: :modified
        ) { |_p| flunk "traverse should not run" }
      end
      assert_match(/invalid.*range/i, err.message)
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Validated traverse runs range check after query validation.
  def test_traverse_after_validate_invalid_range_raises_REQ_TREEGREP_MODIFIED_TIME_RANGE
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_raises(Treegrep::SearchRoot::InvalidModifiedTimeRangeError) do
        Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
          effective, "x", "",
          after_time: Time.utc(2027, 1, 1),
          before_time: Time.utc(2026, 1, 1),
          time_field: :modified
        ) { |_p| flunk "traverse should not run" }
      end
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: validate_modified_time_closed_range! — OUTPUT: raise InvalidModifiedTimeRangeError before Find when lower > upper;
  #      after_time/before_time date-only strings are coerced (DATE_ONLY) then compared (RANGE). Message includes coerced
  #      lower/upper Time (S09.GREEN: lib/treegrep/search_root.rb validate_modified_time_closed_range!).
  def test_invalid_range_date_only_strings_error_message_lists_both_calendar_bounds_REQ_TREEGREP_MODIFIED_TIME_RANGE
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidModifiedTimeRangeError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          after_time: "2026-06-01",
          before_time: "2026-01-01",
          time_field: :modified
        ) { |_p| flunk "traverse should not run" }
      end
      assert_includes err.message, "2026-06-01"
      assert_includes err.message, "2026-01-01"
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # How: Equal after and before bounds are valid (closed degenerate interval).
  def test_equal_after_and_before_bounds_allowed_REQ_TREEGREP_MODIFIED_TIME_RANGE
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "on.txt")
      File.write(path, "o")
      t = Time.utc(2026, 5, 15, 10, 0, 0)
      File.utime(t, t, path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: t,
        before_time: t,
        time_field: :modified
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end
end
