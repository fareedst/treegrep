# frozen_string_literal: true

module Treegrep
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  module UsageHelp
    module_function

    # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
    # How: Static summary only — no search, no Git ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
    def concise_usage_text
      <<~TEXT
        treegrep — concise usage

        Showing help does not run a search.

        Main query types
          • File name — match against the file basename (substring or regex; case modes via the library).
          • Content — scan file lines for a literal or regex pattern (with optional case modes and size limits).

        Major filters
          • Time bounds — restrict files by modified or created time (after / before, with a time field).
          • Excluded directories — skip by directory name, relative path, or relative path pattern.
          • Git scope — optionally limit paths to tracked, untracked, staged, modified, commit, or range views (when using Git integration).

        For programmatic use, see the Treegrep library modules (SearchRoot, SearchRun, SearchMatch).
      TEXT
    end

    # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
    # How: HELP_REQUESTED? — argv contains --help or -h (same as FUNCTION HELP_REQUESTED? in essence_pseudocode).
    def help_requested?(argv)
      argv.include?("--help") || argv.include?("-h")
    end
  end
end
