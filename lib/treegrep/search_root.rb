# frozen_string_literal: true

require "find"
require_relative "search_run"

module Treegrep
  module SearchRoot
    class InvalidSearchRootError < StandardError; end

    module_function

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
    # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
    # How: FUNCTION EFFECTIVE_SEARCH_ROOT — validate_process_cwd! (CONTRACT INPUT); then empty user_root_path → default_branch_effective_root(process_cwd); else RESOLVE_EXPLICIT_SEARCH_ROOT.
    def effective_search_root(user_root_path, process_cwd)
      validate_process_cwd!(process_cwd)
      if empty_user_root?(user_root_path)
        default_branch_effective_root(process_cwd)
      else
        resolve_explicit_search_root(user_root_path, process_cwd)
      end
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: PROCEDURE ATTACH_SUMMARY_SEARCH_ROOT — SET run_summary.effective_search_root TO DISPLAY_PATH(effective_root).
    def attach_summary_search_root(run_summary, effective_root)
      run_summary["effective_search_root"] = display_path(effective_root)
    end

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: PROCEDURE TRAVERSE_FOR_SEARCH — enumerate files under effective_root (Find.find; files only).
    def traverse_for_search(effective_root, &match_callback)
      Find.find(effective_root.to_s) do |path|
        match_callback.call(path) if File.file?(path)
      end
    end

    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: COMPOSITION thin entry — Treegrep::SearchRun.validate_search_run_queries! then TRAVERSE_FOR_SEARCH; same ORDER slice as essence_pseudocode (legacy traverse_for_search callers unchanged).
    def traverse_for_search_after_validating_queries(effective_root, filename_query, content_query, &match_callback)
      Treegrep::SearchRun.validate_search_run_queries!(filename_query, content_query)
      traverse_for_search(effective_root, &match_callback)
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA CANONICAL_DIRECTORY_PATH(process_cwd) — File.realpath for existing directory (essence_pseudocode).
    def canonical_directory_path(path_string)
      File.realpath(path_string)
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA DISPLAY_PATH — stable summary string for absolute directory path.
    def display_path(absolute_directory_path)
      absolute_directory_path.to_s
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: TRIM_TO_EMPTY / empty_user_root? — absent, empty, or whitespace-only uses default-root branch (not explicit path).
    def empty_user_root?(user_root_path)
      user_root_path.nil? || user_root_path.to_s.strip.empty?
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: PROCEDURE validate_process_cwd! — CONTRACT EFFECTIVE_SEARCH_ROOT INPUT (process_cwd absolute directory); nil → InvalidSearchRootError;
    # existing path that is not a directory (e.g. plain file) → InvalidSearchRootError before default_branch_effective_root / RESOLVE_EXPLICIT_SEARCH_ROOT.
    # Missing process_cwd path is not checked here — default-branch ENOENT and explicit expand still apply.
    def validate_process_cwd!(process_cwd)
      raise InvalidSearchRootError, "process_cwd must be an absolute directory path (was nil)" if process_cwd.nil?

      path = process_cwd.to_s
      return unless existing_non_directory_path?(path)

      raise InvalidSearchRootError,
            "process_cwd must be an absolute directory path (not a directory: #{process_cwd})"
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA EXISTS && !IS_DIRECTORY — used only by validate_process_cwd! (essence_pseudocode PROCEDURE branch).
    def existing_non_directory_path?(path_string)
      File.exist?(path_string) && !File.directory?(path_string)
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
    # How: FUNCTION EFFECTIVE_SEARCH_ROOT THEN-branch — CANONICAL_DIRECTORY_PATH(process_cwd); Errno::ENOENT → InvalidSearchRootError (message pattern shared with missing explicit root slice).
    def default_branch_effective_root(process_cwd)
      canonical_directory_path(process_cwd)
    rescue Errno::ENOENT
      raise InvalidSearchRootError, "Search root does not exist: #{process_cwd}"
    end

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
    # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
    # How: FUNCTION RESOLVE_EXPLICIT_SEARCH_ROOT — expand_path then CANONICAL_DIRECTORY_PATH; ENOENT → missing-path error;
    # resolved non-directory (e.g. file; symlinks followed per platform) → directory-required error.
    def resolve_explicit_search_root(user_root_path, process_cwd)
      joined = File.expand_path(user_root_path.to_s, process_cwd.to_s)
      canonical = canonical_directory_path(joined)
      unless File.directory?(canonical)
        raise InvalidSearchRootError, "Search root must be a directory: #{user_root_path}"
      end
      canonical
    rescue Errno::ENOENT
      raise InvalidSearchRootError, "Search root does not exist: #{user_root_path}"
    end

    private_class_method :canonical_directory_path, :default_branch_effective_root, :display_path,
                         :empty_user_root?, :existing_non_directory_path?, :resolve_explicit_search_root,
                         :validate_process_cwd!
  end
end
