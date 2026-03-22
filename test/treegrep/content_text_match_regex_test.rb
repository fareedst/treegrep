# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: content body regex — REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH
class ContentTextMatchRegexTest < Minitest::Test
  # How: Example 1 — port=\d+ matches line containing port=3000; full line returned.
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

  # How: Valid regex matching no line — empty list, no error.
  def test_regex_matching_no_line_returns_empty_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "hello\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "^nomatch$", regex: true)
    end
  end

  # How: Dot in regex is wildcard (not literal); differs from text mode.
  def test_dot_in_regex_matches_any_char_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "x9y\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "x.y", regex: true)
      refute_empty hits
      assert_equal "x9y", hits.first[:line]
    end
  end

  # How: Precompiled regexp: optional regexp keyword skips re-parse per file in batch callers.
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
