# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
class ContentTextMatchLiteralTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: REQ example 1 — text mode (regex: false); line user_id=42; query user_id → 1-based line number + full line (path from caller).
  def test_user_id_query_matches_line_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "data.txt")
      File.write(path, "other\nuser_id=42\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "user_id", regex: false, smart_case: false)
      assert_equal 1, hits.size
      assert_equal 2, hits.first[:line_number]
      assert_equal "user_id=42", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Active content filter + no substring → empty hits (file omitted from content-filtered results).
  def test_no_match_returns_empty_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "hello\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "user_id", regex: false, smart_case: false)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Text mode — metacharacters are literal (e.g. "." is not regexp).
  def test_dot_in_query_is_literal_not_regex_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "x.txt")
      File.write(path, "a.c\nabc\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, ".", regex: false, smart_case: false)
      assert_equal 1, hits.size
      assert_equal "a.c", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: One hit record per matching line (path still supplied by caller per hit).
  def test_multiple_matching_lines_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "m.txt")
      File.write(path, "foo\nfoo bar\nbaz\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "foo", regex: false, smart_case: false)
      assert_equal 2, hits.size
      assert_equal [1, 2], hits.map { |h| h[:line_number] }
    end
  end
end

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
class ContentTextMatchEmptyQueryTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Empty / whitespace-only — content filter inactive; matches_in_file refuses (caller skips scan).
  def test_content_filter_inactive_for_empty_and_whitespace_REQ_TREEGREP_CONTENT_TEXT_MATCH
    refute Treegrep::ContentTextMatch.content_filter_active?("")
    refute Treegrep::ContentTextMatch.content_filter_active?("  \t ")
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  def test_matches_in_file_empty_query_raises_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "x")
      assert_raises(ArgumentError) { Treegrep::ContentTextMatch.matches_in_file(path, "") }
    end
  end
end

# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
# Test group: FUNCTION MATCHES_IN_FILE — FILE_BYTE_SIZE gate + UTF-8 line loop (same token set as IMPL essence_pseudocode for MATCHES_IN_FILE).
class ContentTextMatchMaxFileBytesTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
  # How: FILE_BYTE_SIZE gate — empty hits when size >= positive max; below max — line iteration finds needle (REQ-TREEGREP_CONTENT_TEXT_MATCH + case modes + REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH).
  def test_matches_in_file_respects_max_file_bytes_REQ_TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "capped.txt")
      body = "needle\n"
      File.write(path, body)
      byte_size = File.size(path)
      assert_operator byte_size, :>, 0, "fixture must have positive byte size"

      # REQ boundary: size >= limit → no content hits (example_acceptance uses size == limit).
      hits_at_limit = Treegrep::ContentTextMatch.matches_in_file(
        path,
        "needle",
        max_content_file_bytes: byte_size
      )
      assert_empty hits_at_limit, "at-or-above limit must yield no hits per REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH"

      hits_when_file_bytes_exceed_max = Treegrep::ContentTextMatch.matches_in_file(
        path,
        "needle",
        max_content_file_bytes: byte_size - 1
      )
      assert_empty hits_when_file_bytes_exceed_max, "when File.size >= max (here 7 >= 6) skip scan — empty hits"

      hits_below_limit = Treegrep::ContentTextMatch.matches_in_file(
        path,
        "needle",
        max_content_file_bytes: byte_size + 1
      )
      refute_empty hits_below_limit, "below limit must scan and find needle"
      assert_equal "needle", hits_below_limit.first[:line].chomp
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # How: Missing path — no line reads; empty hits ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]).
  def test_missing_file_returns_empty_hits_not_unreadable_REQ_TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
    missing = File.join(Dir.mktmpdir, "nope.txt")
    assert_empty Treegrep::ContentTextMatch.matches_in_file(missing, "x", regex: false, smart_case: false)
  end
end
