# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: smart-case content text — REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
class ContentTextMatchSmartCaseTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: REQ example 1 — text mode (regex: false), smart_case; no upper in query → insensitive; token matches line Token.
  def test_token_smart_matches_Token_line_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "Token\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "token", smart_case: true, regex: false)
      assert_equal 1, hits.size
      assert_equal "Token", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # How: REQ example 2 — upper in query (TOken) → sensitive; substring not in line Token.
  def test_TOken_smart_does_not_match_Token_line_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "Token\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "TOken", smart_case: true, regex: false)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # How: REQ boundary — digits without uppercase letters do not force sensitive mode.
  def test_tok3n_smart_matches_Tok3n_line_when_no_upper_in_query_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "x Tok3n y\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "tok3n", smart_case: true, regex: false)
      assert_equal 1, hits.size
      assert_equal "x Tok3n y", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # How: REQ boundary — one uppercase in query forces case-sensitive include?.
  def test_Tok3n_smart_requires_matching_case_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "x tok3n y\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "Tok3n", smart_case: true, regex: false)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # How: REQ boundary — punctuation in query without uppercase still uses insensitive branch.
  def test_foo_bar_smart_matches_Foo_Bar_line_when_no_upper_in_query_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "see Foo-Bar here\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "foo-bar", smart_case: true, regex: false)
      assert_equal 1, hits.size
      assert_equal "see Foo-Bar here", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # How: smart_case ignores case_sensitive — lowercase query stays insensitive even if case_sensitive true.
  def test_smart_case_true_ignores_case_sensitive_true_for_lowercase_query_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "Token\n")
      refute_empty Treegrep::ContentTextMatch.matches_in_file(path, "token", case_sensitive: true, smart_case: true, regex: false)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # How: smart_case ignores case_sensitive — any upper in query stays sensitive even if case_sensitive false.
  def test_smart_case_true_ignores_case_sensitive_false_when_query_has_upper_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "a.txt")
      File.write(path, "Token\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "TOken", case_sensitive: false, smart_case: true, regex: false)
    end
  end
end
