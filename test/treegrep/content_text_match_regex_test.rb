# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: content body regex — REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH
class ContentTextMatchRegexTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  # How: REQ example 1 — regex mode; port=\d+ matches line port=3000; hit has line_number + full line (path from caller).
  def test_port_digit_class_matches_line_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "cfg.txt")
      File.write(path, "host=localhost\nport=3000\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "port=\\d+", regex: true)
      assert_equal 1, hits.size
      assert_equal 2, hits.first[:line_number]
      assert_equal "port=3000", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # How: REQ boundary — valid regex, no matching line → empty hits, no error (capture groups out of scope).
  def test_regex_matching_no_line_returns_empty_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "hello\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "^nomatch$", regex: true)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # How: Regexp#match? per line — '.' is wildcard vs literal text mode.
  def test_dot_in_regex_matches_any_char_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "x9y\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "x.y", regex: true)
      refute_empty hits
      assert_equal "x9y", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # How: Optional regexp: — reuse compiled Regexp across files (same match? semantics).
  def test_regexp_keyword_uses_passed_regexp_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "ab\n")
      re = Regexp.new("a+b")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "unused", regex: true, regexp: re)
      refute_empty hits
    end
  end
end
