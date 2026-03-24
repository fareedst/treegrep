# frozen_string_literal: true

require "optparse"
require_relative "usage_help"
require_relative "search_root"
require_relative "search_run"
require_relative "search_match"

module Treegrep
  # [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
  # Command-line interface mapping argv to SearchRoot / SearchRun entry points (stdlib OptionParser only).
  module CLI
    EXIT_OK = 0
    EXIT_USAGE = 1
    EXIT_ERROR = 2

    module_function

    def help_text
      <<~TEXT.chomp
        #{UsageHelp.concise_usage_text}

        --- CLI usage ---

        #{cli_synopsis_and_flags}
      TEXT
    end

    def cli_synopsis_and_flags
      <<~FLAGS
        Usage: treegrep [options] [--] [PATH]

        At least one of --name / -n or --content / -e is required (non-empty after strip).

        Queries
          -n, --name STRING           File basename substring or pattern
          -e, --content STRING       Content substring or pattern
              --match-logic and|or   When both queries active (default: and)

        Search root
              --root PATH            Search root (default: current directory)
          PATH                       Optional positional root (if --root not set)

        Output
              --format FORMAT        text (default), json, or yaml
              --absolute-paths       Print expanded absolute paths
              --sort ORDER           path, modified, or created
              --count                Print only match count (text mode)
              --max-results N        Stop after N matching paths

        Match modes
              --name-regex           Treat --name as a Ruby regexp
              --content-regex        Treat --content as a Ruby regexp
          -i, --ignore-case          Case-insensitive (non-regex: both dimensions; regex: compile with /i)
              --invert-name          Invert file-name match
              --invert-content       Invert content match
              --word-regexp          Whole-word content match (non-regex only)
              --max-content-file-bytes N  Skip content scan when file size >= N
              --content-include-binary    Scan files sniffed as binary

        Tree & path filters
              --include-hidden
              --follow-symlinks
              --include-ext EXT      Repeatable (e.g. .rb or rb)
              --exclude-ext EXT      Repeatable
              --exclude-dir NAME     Repeatable (directory basename)
              --exclude-dir-relative REL  Repeatable (path relative to root)
              --exclude-dir-regex PAT   Repeatable (Ruby regexp source, matched against rel path)
              --min-depth N
              --max-depth N

        Time bounds (see library README for coercion)
              --after TIME
              --before TIME
              --time-field FIELD     modified or created

        Git (repository must contain search root)
              --git-scope SCOPE      tracked, untracked, staged, modified_unstaged, staged_and_modified,
                                    specific_commit, commit_range, or all
              --commit-ref REF       For specific_commit
              --commit-range RANGE   For commit_range
              --include-deleted      Include deleted paths in commit scopes
              --no-include-renamed   Omit rename/copy sources in commit scopes
              --history-content-source SRC  working_tree_only or commit_snapshot (specific_commit only)

        Permissions
              --permission MODE      fail (default), warn, or silent

        Exit codes: 0 success, 1 usage, 2 error.
      FLAGS
    end

    def run(argv)
      opts, paths = parse_argv(argv)
      return EXIT_OK if opts[:help]

      if paths.size > 1
        warn "treegrep: extra arguments: #{paths[1..].join(' ')} — expected at most one PATH (see --help)"
        return EXIT_USAGE
      end

      user_root = opts[:root] || paths.first || ""
      filename_query = opts[:name].to_s
      content_query = opts[:content].to_s

      unless SearchRun.name_query_active?(filename_query) || SearchRun.content_query_active?(content_query)
        warn "treegrep: specify --name and/or --content (non-empty); try --help or -h"
        return EXIT_USAGE
      end

      cwd = Dir.pwd
      effective_root = SearchRoot.effective_search_root(user_root, cwd)
      search_kw = build_search_kwargs(opts)

      if opts[:count] && opts[:format] != :text
        warn "treegrep: --count applies to text output; ignoring --format"
      end

      run_search(effective_root, filename_query, content_query, opts, search_kw)
    rescue OptionParser::InvalidOption, OptionParser::AmbiguousOption, OptionParser::MissingArgument => e
      warn "treegrep: #{e.message}"
      EXIT_USAGE
    rescue SearchRun::EmptySearchQueriesError => e
      warn "treegrep: #{e.message}"
      EXIT_USAGE
    rescue StandardError => e
      warn "treegrep: #{e.class}: #{e.message}"
      EXIT_ERROR
    end

    def parse_argv(argv)
      opts = {
        name: nil,
        content: nil,
        root: nil,
        match_logic: :and,
        format: :text,
        absolute_paths: false,
        sort_results: nil,
        count: false,
        max_results: nil,
        name_regex: false,
        content_regex: false,
        ignore_case: false,
        invert_name: false,
        invert_content: false,
        word_regexp: false,
        max_content_file_bytes: nil,
        content_include_binary: false,
        include_hidden: false,
        follow_symlinks: false,
        include_exts: [],
        exclude_exts: [],
        exclude_dirs: [],
        exclude_dir_relatives: [],
        exclude_dir_regexes: [],
        min_depth: nil,
        max_depth: nil,
        after_time: nil,
        before_time: nil,
        time_field: nil,
        git_scope: nil,
        commit_ref: nil,
        commit_range: nil,
        include_deleted: nil,
        include_renamed: nil,
        history_content_source: nil,
        permission: :fail,
        help: false
      }

      parser = OptionParser.new do |op|
        op.banner = "treegrep - search files by name and/or content"
        op.on("-h", "--help", "Show help") { opts[:help] = true }
        op.on("-n", "--name STRING", "File name query") { |s| opts[:name] = s }
        op.on("-e", "--content STRING", "Content query") { |s| opts[:content] = s }
        op.on("--match-logic LOGIC", String, "Match logic when both queries active (and|or)") do |s|
          v = s.downcase.to_sym
          unless SearchMatch.supported_match_logics.include?(v)
            raise OptionParser::InvalidArgument, s
          end
          opts[:match_logic] = v
        end
        op.on("--root PATH", "Search root directory") { |s| opts[:root] = s }
        op.on("--format FORMAT", String, "Output format (text|json|yaml)") do |s|
          v = s.downcase.to_sym
          raise OptionParser::InvalidArgument, s unless %i[text json yaml].include?(v)

          opts[:format] = v
        end
        op.on("--absolute-paths", "Use absolute paths in output") { opts[:absolute_paths] = true }
        op.on("--sort ORDER", String, "Sort matches (path|modified|created)") do |s|
          v = s.downcase.to_sym
          raise OptionParser::InvalidArgument, s unless %i[path modified created].include?(v)

          opts[:sort_results] = v
        end
        op.on("--count", "Print match count only") { opts[:count] = true }
        op.on("--max-results N", Integer, "Limit matching paths") { |n| opts[:max_results] = n }
        op.on("--name-regex", "Interpret name query as regexp") { opts[:name_regex] = true }
        op.on("--content-regex", "Interpret content query as regexp") { opts[:content_regex] = true }
        op.on("-i", "--ignore-case", "Case-insensitive matching") { opts[:ignore_case] = true }
        op.on("--invert-name", "Invert file-name match") { opts[:invert_name] = true }
        op.on("--invert-content", "Invert content match") { opts[:invert_content] = true }
        op.on("--word-regexp", "Whole-word content (non-regex)") { opts[:word_regexp] = true }
        op.on("--max-content-file-bytes N", Integer, "Content scan byte cap") { |n| opts[:max_content_file_bytes] = n }
        op.on("--content-include-binary", "Do not skip binary files for content") { opts[:content_include_binary] = true }
        op.on("--include-hidden", "Include hidden files and directories") { opts[:include_hidden] = true }
        op.on("--follow-symlinks", "Follow symlinks when traversing") { opts[:follow_symlinks] = true }
        op.on("--include-ext EXT", "Include extension (repeatable)") { |s| opts[:include_exts] << s }
        op.on("--exclude-ext EXT", "Exclude extension (repeatable)") { |s| opts[:exclude_exts] << s }
        op.on("--exclude-dir NAME", "Exclude directory basename (repeatable)") { |s| opts[:exclude_dirs] << s }
        op.on("--exclude-dir-relative REL", "Exclude relative dir path (repeatable)") { |s| opts[:exclude_dir_relatives] << s }
        op.on("--exclude-dir-regex PAT", "Exclude dir path regexp (repeatable)") { |s| opts[:exclude_dir_regexes] << s }
        op.on("--min-depth N", Integer, "Minimum file depth") { |n| opts[:min_depth] = n }
        op.on("--max-depth N", Integer, "Maximum file depth") { |n| opts[:max_depth] = n }
        op.on("--after TIME", "Lower time bound") { |s| opts[:after_time] = s }
        op.on("--before TIME", "Upper time bound") { |s| opts[:before_time] = s }
        op.on("--time-field FIELD", String, "Time field (modified|created)") do |s|
          v = s.downcase.to_sym
          raise OptionParser::InvalidArgument, s unless %i[modified created].include?(v)

          opts[:time_field] = v
        end
        op.on("--git-scope SCOPE", String, "Git path scope") { |s| opts[:git_scope] = parse_git_scope_string(s) }
        op.on("--commit-ref REF", "Git commit ref (specific_commit)") { |s| opts[:commit_ref] = s }
        op.on("--commit-range RANGE", "Git revision range") { |s| opts[:commit_range] = s }
        op.on("--include-deleted", "Include deleted paths (commit scopes)") { opts[:include_deleted] = true }
        op.on("--no-include-renamed", "Exclude rename sources (commit scopes)") { opts[:include_renamed] = false }
        op.on("--history-content-source SRC", String, "working_tree_only|commit_snapshot") do |s|
          v = s.downcase.to_sym
          unless %i[working_tree_only commit_snapshot].include?(v)
            raise OptionParser::InvalidArgument, s
          end
          opts[:history_content_source] = v
        end
        op.on("--permission MODE", String, "Unreadable entry behavior (fail|warn|silent)") do |s|
          v = s.downcase.to_sym
          raise OptionParser::InvalidArgument, s unless %i[fail warn silent].include?(v)

          opts[:permission] = v
        end
      end

      paths = parser.parse(argv.dup)

      if opts[:help]
        print help_text
        return [opts, paths]
      end

      [opts, paths]
    end

    def parse_git_scope_string(s)
      return nil if s.nil?

      x = s.to_s.strip.downcase.tr("-", "_")
      case x
      when "", "all"
        nil
      when "tracked" then :tracked
      when "untracked" then :untracked
      when "staged" then :staged
      when "modified_unstaged" then :modified_unstaged
      when "staged_and_modified" then :staged_and_modified
      when "specific_commit" then :specific_commit
      when "commit_range" then :commit_range
      else
        raise ArgumentError, "invalid --git-scope #{s.inspect} (expected tracked, untracked, staged, ...)"
      end
    end

    def permission_symbol(mode)
      case mode
      when :fail then :fail_fast
      when :warn then :warn_and_continue
      when :silent then :silent_skip
      else :fail_fast
      end
    end

    def build_filename_match_options(opts)
      h = { regex: opts[:name_regex], smart_case: false }
      h[:invert_match] = true if opts[:invert_name]
      if opts[:name_regex] && opts[:ignore_case]
        q = opts[:name].to_s
        h[:regexp] = Regexp.new(q, Regexp::IGNORECASE) if SearchRun.name_query_active?(q)
      elsif !opts[:name_regex]
        h[:case_sensitive] = !opts[:ignore_case]
      end
      h
    end

    def build_content_match_options(opts)
      h = {
        regex: opts[:content_regex],
        smart_case: false,
        whole_word: opts[:word_regexp],
        include_binary: opts[:content_include_binary]
      }
      h[:invert_match] = true if opts[:invert_content]
      h[:max_content_file_bytes] = opts[:max_content_file_bytes] unless opts[:max_content_file_bytes].nil?
      if opts[:content_regex] && opts[:ignore_case]
        q = opts[:content].to_s
        h[:regexp] = Regexp.new(q, Regexp::IGNORECASE) if SearchRun.content_query_active?(q)
      elsif !opts[:content_regex]
        h[:case_sensitive] = !opts[:ignore_case]
      end
      h
    end

    def build_search_kwargs(opts)
      perm = permission_symbol(opts[:permission])
      unreadable = (perm == :warn_and_continue) ? [] : nil

      kw = {
        match_logic: opts[:match_logic],
        filename_match_options: build_filename_match_options(opts),
        content_match_options: build_content_match_options(opts),
        include_hidden: opts[:include_hidden],
        follow_symlinks: opts[:follow_symlinks],
        permission_behavior: perm,
        unreadable_skipped: unreadable,
        git_scope: opts[:git_scope],
        commit_ref: opts[:commit_ref],
        commit_range: opts[:commit_range],
        history_content_source: opts[:history_content_source],
        min_depth: opts[:min_depth],
        max_depth: opts[:max_depth],
        after_time: opts[:after_time],
        before_time: opts[:before_time],
        time_field: opts[:time_field],
        max_results: opts[:max_results]
      }
      kw[:include_deleted] = opts[:include_deleted] unless opts[:include_deleted].nil?
      kw[:include_renamed] = opts[:include_renamed] unless opts[:include_renamed].nil?

      if opts[:include_exts].any?
        kw[:include_extensions] = opts[:include_exts].flatten.compact.map(&:to_s)
      end
      if opts[:exclude_exts].any?
        kw[:exclude_extensions] = opts[:exclude_exts].flatten.compact.map(&:to_s)
      end
      if opts[:exclude_dirs].any?
        kw[:exclude_dir_names] = opts[:exclude_dirs].flatten.compact.map(&:to_s)
      end
      if opts[:exclude_dir_relatives].any?
        kw[:exclude_dir_relative_paths] = opts[:exclude_dir_relatives].flatten.compact.map(&:to_s)
      end
      if opts[:exclude_dir_regexes].any?
        kw[:exclude_dir_relative_path_regexes] = opts[:exclude_dir_regexes].flatten.compact.map(&:to_s)
      end
      kw
    end

    def output_extras(opts)
      { sort_results: opts[:sort_results], absolute_paths: opts[:absolute_paths] }
    end

    def run_search(effective_root, filename_query, content_query, opts, search_kw)
      if opts[:count]
        n = SearchRoot.count_matching_paths_after_validating_queries(
          effective_root, filename_query, content_query, **search_kw
        )
        puts SearchRun.format_text_search_output(
          count_only: true,
          match_count: n,
          unreadable_skipped: search_kw[:unreadable_skipped]
        )
        return EXIT_OK
      end

      fmt = opts[:format]
      out_kw = search_kw.merge(output_extras(opts))
      case fmt
      when :json
        puts SearchRun.format_json_search_output(effective_root, filename_query, content_query, **out_kw)
      when :yaml
        puts SearchRun.format_yaml_search_output(effective_root, filename_query, content_query, **out_kw)
      else
        lines = text_listing_lines(effective_root, filename_query, content_query, out_kw)
        skipped = search_kw[:unreadable_skipped]
        puts SearchRun.format_text_search_output(
          count_only: false,
          match_count: lines.size,
          listing_lines: lines,
          unreadable_skipped: skipped
        )
      end
      EXIT_OK
    end

    def text_listing_lines(effective_root, filename_query, content_query, search_kw)
      kw = search_kw.dup
      if SearchRun.content_query_active?(content_query)
        SearchRun.collect_content_match_text_listing_lines(
          effective_root, filename_query, content_query, **kw
        )
      else
        SearchRun.collect_filename_only_text_listing_lines(
          effective_root, filename_query, content_query, **kw
        )
      end
    end
  end
end
