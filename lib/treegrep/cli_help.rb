# frozen_string_literal: true

module Treegrep
  # [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY]
  # [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # Plain-text help layout: fixed columns, grouped sections; no TTY or width probing ([REQ-TREEGREP_DECORATED_HELP_DISPLAY]).
  module CliHelp
    module_function

    # Left column: 2 spaces + "-x, --long ARG" or 6 spaces + "--long ARG" so `--` aligns (fixed-width; pager-safe).
    SECTION_ROWS = [
      ["Queries", [
        ["  -n, --name STRING", "File basename substring or pattern"],
        ["  -e, --content STRING", "Content substring or pattern"],
        ["  -d, --dir STRING", "Directory basename (dir-only; CI literal; not combinable with -n/-e)"],
        ["      --match-logic LOGIC", "When both queries active: and or or (default: and)"]
      ]],
      ["Search root", [
        ["      --root PATH", "Search root (default: current directory)"],
        ["      PATH", "Optional positional root if --root not set"]
      ]],
      ["Output", [
        ["      --format FORMAT", "text (default), json, or yaml"],
        ["      --absolute-paths", "Print expanded absolute paths"],
        ["      --sort ORDER", "path, modified, or created"],
        ["      --text-style STYLE", "grouped (default) or plain (legacy path:line:text per hit)"],
        ["      --count", "Print only match count (text mode)"],
        ["      --max-results N", "Stop after N matching paths"],
        ["      --no-header", "Suppress stderr report header on search runs"],
        ["      --quiet-header", "Same as --no-header"],
        ["      --no-color", "Disable ANSI color/style in text mode"]
      ]],
      ["Match modes", [
        ["      --name-regex", "Treat --name as a Ruby regexp"],
        ["      --content-regex", "Treat --content as a Ruby regexp"],
        ["  -i, --ignore-case", "Case-insensitive (non-regex: both; regex: compile with /i)"],
        ["      --invert-name", "Invert file-name match"],
        ["      --invert-content", "Invert content match"],
        ["      --word-regexp", "Whole-word content match (non-regex only)"],
        ["      --max-content-file-bytes SIZE", "Alias: --max-content-size"],
        ["", "  Content scan is skipped when file size >= cap (no line hits under non-invert rules)."],
        ["", "  Cap: integer bytes, or binary suffix (K M G T, e.g. 512M, 1G = 1 GiB)."],
        ["", "  Default when omitted: 1 GiB. Disable: --max-content-file-bytes 0 or unlimited."],
        ["      --content-include-binary", "Scan files sniffed as binary"]
      ]],
      ["Filters", [
        ["      --include-hidden", "Include hidden files and directories"],
        ["      --follow-symlinks", "Follow symlinks when traversing"],
        ["      --include-ext EXT", "Include extension (repeatable; e.g. .rb or rb)"],
        ["      --exclude-ext EXT", "Exclude extension (repeatable)"],
        ["      --exclude-dir NAME", "Exclude directory basename (repeatable)"],
        ["      --exclude-dir-relative REL", "Exclude relative dir path (repeatable)"],
        ["      --exclude-dir-regex PAT", "Exclude dir path regexp (repeatable; Ruby source)"],
        ["      --min-depth N", "Minimum file depth under root"],
        ["      --max-depth N", "Maximum file depth under root"]
      ]],
      ["Time bounds", [
        ["      --after TIME", "Lower time bound (see docs/api.md for coercion)"],
        ["      --before TIME", "Upper time bound"],
        ["      --time-field FIELD", "modified or created"]
      ]],
      ["Git", [
        ["      --git-scope SCOPE", "tracked, untracked, staged, modified_unstaged, staged_and_modified, specific_commit, commit_range, or all"],
        ["      --commit-ref REF", "For specific_commit scope"],
        ["      --commit-range RANGE", "For commit_range scope"],
        ["      --include-deleted", "Include deleted paths in commit scopes"],
        ["      --no-include-renamed", "Omit rename/copy sources in commit scopes"],
        ["      --history-content-source SRC", "working_tree_only or commit_snapshot (specific_commit only)"]
      ]],
      ["Permissions", [
        ["      --permission MODE", "Unreadable entry behavior: fail (default), warn, or silent"]
      ]],
      ["General", [
        ["  -h, --help", "Show this help and exit"],
        ["  -V, --version", "Print version and exit"]
      ]]
    ].freeze

    EXAMPLES_BLOCK = <<~EXAMPLES.chomp
      Examples
        treegrep -e PATTERN
        treegrep -n .rb -e def
        treegrep -e foo --format json .
        treegrep -e bar --no-color
        treegrep -e bar --text-style plain
    EXAMPLES

    def synopsis_and_flags_body
      max_left = SECTION_ROWS.flat_map { |_, rows| rows.map { |left, _| left.length } }.max
      gap = 2
      lines = []
      lines << "Usage: treegrep [options] [--] [PATH]"
      lines << ""
      lines << "At least one of --dir / -d, --name / -n, or --content / -e is required (non-empty after strip)."
      lines << "--dir is dir-only (case-insensitive literal on directory basename); do not combine with -n or -e."
      lines << ""

      SECTION_ROWS.each do |title, rows|
        lines << title
        rows.each do |left, desc|
          if left.empty?
            lines << "#{' ' * (max_left + gap)}#{desc}"
          else
            pad = max_left - left.length
            lines << "#{left}#{' ' * pad}#{' ' * gap}#{desc}"
          end
        end
        lines << ""
      end

      lines << EXAMPLES_BLOCK
      lines << ""
      lines << "Exit codes: 0 success, 1 usage, 2 error."
      lines.join("\n")
    end
  end
end
