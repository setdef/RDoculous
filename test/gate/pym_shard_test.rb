# frozen_string_literal: true

require "ferro/kdl"
require "yaml"
require_relative "../test_helper"
require_relative "../../tasks/pym/shard"

# CI splits Poka-Yoke Mutation's scope into shards, one job each, and the
# release waits for every one. Together the shards have to verify each file
# of the scope once, or a file would go unverified.
class PymShardTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  PATHS = %w[lib/a.rb lib/b.rb lib/c/d.rb lib/c/e.rb lib/f.rb lib/g.rb lib/h.rb lib/i.rb].freeze

  def test_the_shards_hold_each_file_once
    files = (1..3).flat_map { PymShard.new(number: it, count: 3).files(PATHS) }

    assert_equal PATHS.sort, files.sort
  end

  # So that a shard's time changes only with the files that changed.
  def test_a_file_keeps_its_shard_when_another_file_is_added
    before = (1..3).map { PymShard.new(number: it, count: 3).files(PATHS) }
    after = (1..3).map { PymShard.new(number: it, count: 3).files(%w[lib/0.rb] + PATHS) - %w[lib/0.rb] }

    assert_equal before, after
  end

  def test_refuses_a_shard_outside_its_count = [[0, 4], [5, 4], [1, 0]].each do |number, count|
    assert_raises(ArgumentError) { PymShard.new(number:, count:) }
  end

  def test_takes_its_number_and_count_as_rake_passes_them = assert_equal PymShard.new(number: 2, count: 4), PymShard.new(number: "2", count: "4")

  def test_the_scope_is_pym_s
    document = Ferro::Kdl::KdlDocument.parse(File.read(File.join(ROOT, ".config/pym/config.kdl")))
    scope = document.nodes.find { it.name.value == "scope" }

    assert_equal [PymShard::SCOPE], scope.entries.map { it.value.as_string.to_s }
  end

  def test_ci_runs_every_shard_once
    job = YAML.safe_load_file(File.join(ROOT, ".github/workflows/ci.yml")).dig("jobs", "pym")
    shards = job.dig("strategy", "matrix", "shard")
    step = job["steps"].find { it["run"]&.include?("rake") }

    assert_equal (1..(shards.size)).to_a, shards
    assert_equal({ "SHARD" => "${{ matrix.shard }}", "SHARDS" => "${{ strategy.job-total }}" }, step["env"])
    assert_includes step["run"], %(rake "pym[${SHARD},${SHARDS}]")
  end
end
