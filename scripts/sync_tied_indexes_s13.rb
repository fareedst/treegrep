# frozen_string_literal: true
# S13 [PROC-AGENT_REQ_CHECKLIST]: merge any detail file under tied/*/ that is missing from YAML indexes.
# Run from repo root: ruby scripts/sync_tied_indexes_s13.rb

require "yaml"
require "time"

ROOT = File.expand_path("..", __dir__)

def load_yaml(path)
  # TIED indexes use YAML timestamps; Psych safe_load rejects Time.
  if YAML.respond_to?(:unsafe_load_file)
    YAML.unsafe_load_file(path)
  else
    YAML.unsafe_load(File.read(path))
  end
end

def ts
  Time.now.utc.strftime("%Y-%m-%dT%H:%M:%S.000Z")
end

def meta(reason)
  {
    "last_updated" => {
      "date" => ts,
      "author" => "AI Agent",
      "reason" => reason
    }
  }
end

# ARCH detail YAML uses either nested { requirements:, implementation: } or a flat token list.
def arch_requirements_and_implementation(body)
  cr = body["cross_references"]
  case cr
  when Hash
    [Array(cr["requirements"]).compact.map(&:to_s), Array(cr["implementation"]).compact.map(&:to_s)]
  when Array
    toks = cr.compact.map(&:to_s)
    [toks.select { |t| t.start_with?("REQ-") }, toks.select { |t| t.start_with?("IMPL-") }]
  else
    [[], []]
  end
end

def impl_cross_reference_list(body)
  cr = body["cross_references"]
  case cr
  when Array
    cr.compact.map(&:to_s)
  when Hash
    cr.values.flatten.compact.map(&:to_s)
  else
    []
  end
end

# --- requirements ---
req_path = File.join(ROOT, "tied/requirements.yaml")
req_idx = load_yaml(req_path)
Dir.glob(File.join(ROOT, "tied/requirements/REQ-*.yaml")).sort.each do |path|
  data = load_yaml(path)
  next unless data.is_a?(Hash) && data.any?

  token, body = data.first
  next unless token.is_a?(String) && body.is_a?(Hash)
  next if req_idx[token]

  tr = (body["traceability"] || {}).dup
  tr["code_annotations"] = (Array(tr["code_annotations"]) + [token]).uniq
  req_idx[token] = {
    "name" => body["name"] || token,
    "category" => body["category"] || "Functional",
    "priority" => body["priority"] || "P1",
    "status" => body["status"] || "Implemented",
    "detail_file" => "requirements/#{token}.yaml",
    "traceability" => tr,
    "metadata" => meta("S13 [PROC-AGENT_REQ_CHECKLIST] index sync from detail (missing index record)")
  }
end
File.write(req_path, req_idx.to_yaml(line_width: -1))

# --- architecture ---
arch_path = File.join(ROOT, "tied/architecture-decisions.yaml")
arch_idx = load_yaml(arch_path)
Dir.glob(File.join(ROOT, "tied/architecture-decisions/ARCH-*.yaml")).sort.each do |path|
  data = load_yaml(path)
  next unless data.is_a?(Hash) && data.any?

  token, body = data.first
  next unless token.is_a?(String) && body.is_a?(Hash)
  next if arch_idx[token]

  reqs, impls = arch_requirements_and_implementation(body)
  code_ann = [token, *reqs, *impls].uniq
  arch_idx[token] = {
    "name" => body["name"] || token,
    "status" => body["status"] || "Active",
    "detail_file" => "architecture-decisions/#{token}.yaml",
    "traceability" => {
      "requirements" => reqs,
      "implementation" => impls,
      "code_annotations" => code_ann
    },
    "metadata" => meta("S13 [PROC-AGENT_REQ_CHECKLIST] index sync from detail (missing index record)")
  }
end
File.write(arch_path, arch_idx.to_yaml(line_width: -1))

# --- implementation ---
impl_path = File.join(ROOT, "tied/implementation-decisions.yaml")
impl_idx = load_yaml(impl_path)
Dir.glob(File.join(ROOT, "tied/implementation-decisions/IMPL-*.yaml")).sort.each do |path|
  data = load_yaml(path)
  next unless data.is_a?(Hash) && data.any?

  token, body = data.first
  next unless token.is_a?(String) && body.is_a?(Hash)
  next if impl_idx[token]

  impl_idx[token] = {
    "name" => body["name"] || token,
    "status" => body["status"] || "Active",
    "testability" => body["testability"] || "integration",
    "cross_references" => impl_cross_reference_list(body),
    "detail_file" => "implementation-decisions/#{token}.yaml",
    "metadata" => meta("S13 [PROC-AGENT_REQ_CHECKLIST] index sync from detail (missing index record)")
  }
end
File.write(impl_path, impl_idx.to_yaml(line_width: -1))

# --- semantic-tokens: REQ / ARCH / IMPL present in indexes ---
st_path = File.join(ROOT, "tied/semantic-tokens.yaml")
st = load_yaml(st_path)

req_idx = load_yaml(req_path)
arch_idx = load_yaml(arch_path)
impl_idx = load_yaml(impl_path)

req_idx.each_key do |tok|
  next unless tok.start_with?("REQ-")
  next if st[tok]

  body = req_idx[tok]
  tr = body["traceability"] || {}
  archs = Array(tr["architecture"])
  impls = Array(tr["implementation"])
  st[tok] = {
    "type" => "REQ",
    "name" => body["name"] || tok,
    "category" => body["category"] || "Functional",
    "status" => body["status"] || "Implemented",
    "description" => "See #{tok} detail YAML ([PROC-AGENT_REQ_CHECKLIST] S13 sync).",
    "cross_references" => (archs + impls).uniq,
    "source_index" => "requirements.yaml",
    "detail_file" => body["detail_file"] || "requirements/#{tok}.yaml",
    "metadata" => meta("S13 [PROC-AGENT_REQ_CHECKLIST] semantic-tokens sync")
  }
end

arch_idx.each_key do |tok|
  next unless tok.start_with?("ARCH-")
  next if st[tok]

  body = arch_idx[tok]
  tr = body["traceability"] || {}
  reqs = Array(tr["requirements"])
  impls = Array(tr["implementation"])
  st[tok] = {
    "type" => "ARCH",
    "name" => body["name"] || tok,
    "status" => body["status"] || "Active",
    "description" => "See #{tok} detail YAML ([PROC-AGENT_REQ_CHECKLIST] S13 sync).",
    "cross_references" => (reqs + impls).uniq,
    "source_index" => "architecture-decisions.yaml",
    "detail_file" => body["detail_file"] || "architecture-decisions/#{tok}.yaml",
    "metadata" => meta("S13 [PROC-AGENT_REQ_CHECKLIST] semantic-tokens sync")
  }
end

impl_idx.each_key do |tok|
  next unless tok.start_with?("IMPL-")
  next if st[tok]

  body = impl_idx[tok]
  cr = body["cross_references"]
  cr_list = cr.is_a?(Array) ? cr.compact.map(&:to_s) : impl_cross_reference_list(body)
  st[tok] = {
    "type" => "IMPL",
    "name" => body["name"] || tok,
    "status" => body["status"] || "Active",
    "description" => "See #{tok} detail YAML ([PROC-AGENT_REQ_CHECKLIST] S13 sync).",
    "cross_references" => cr_list,
    "source_index" => "implementation-decisions.yaml",
    "detail_file" => body["detail_file"] || "implementation-decisions/#{tok}.yaml",
    "metadata" => meta("S13 [PROC-AGENT_REQ_CHECKLIST] semantic-tokens sync")
  }
end

File.write(st_path, st.to_yaml(line_width: -1))
puts "S13 sync: wrote requirements, architecture-decisions, implementation-decisions, semantic-tokens"
