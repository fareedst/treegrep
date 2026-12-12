# frozen_string_literal: true

require_relative "filename_text_match"

module Treegrep
  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  module DirectoryBasenameTextMatch
    module_function

    # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
    # How: Directory paths only; basename literal substring, always case-insensitive via FilenameTextMatch ([REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]).
    def keep_path?(path, directory_query)
      return false unless File.directory?(path.to_s)

      FilenameTextMatch.keep_path?(
        path, directory_query,
        case_sensitive: false,
        smart_case: false,
        regex: false
      )
    end
  end
end