# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH — basename eligibility inverted when invert_match true
class FilenameTextMatchInvertTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  def test_invert_rb_excludes_app_rb_includes_notes_txt_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    assert Treegrep::FilenameTextMatch.keep_path?("/tmp/notes.txt", ".rb", regex: false, smart_case: false, invert_match: true)
    refute Treegrep::FilenameTextMatch.keep_path?("/tmp/app.rb", ".rb", regex: false, smart_case: false, invert_match: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  def test_invert_false_same_as_default_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    refute Treegrep::FilenameTextMatch.keep_path?("/tmp/notes.txt", ".rb", regex: false, smart_case: false, invert_match: false)
    assert Treegrep::FilenameTextMatch.keep_path?("/tmp/app.rb", ".rb", regex: false, smart_case: false, invert_match: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  def test_invert_regex_mode_REQ_TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH
    assert Treegrep::FilenameTextMatch.keep_path?("/tmp/notes.txt", "\\.rb$", regex: true, invert_match: true)
    refute Treegrep::FilenameTextMatch.keep_path?("/tmp/app.rb", "\\.rb$", regex: true, invert_match: true)
  end
end
