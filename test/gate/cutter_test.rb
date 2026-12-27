# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require_relative "../test_helper"

# How the workflows call Cutter's (docs/contributors/releasing.md).
class CutterTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  WORKFLOWS = Dir[File.join(ROOT, ".github/workflows/*.yml")].map { YAML.safe_load_file(it) }

  # A job without permissions has those of its workflow.
  JOBS = WORKFLOWS.flat_map { |workflow| workflow.fetch("jobs").values.map { { "permissions" => workflow.fetch("permissions"), **it } } }
  CALLS = JOBS.select { it["uses"]&.start_with?("setdef/Cutter/") }
  BUILD_COP = CALLS.find { it["uses"].include?("/build-cop.yml@") }

  # In a run whose version and release jobs pin two commits of Cutter, Cutter
  # only warns, and releases nothing.
  def test_every_call_pins_one_commit_of_cutter = assert_equal 1, CALLS.map { it["uses"].split("@").last }.uniq.size

  # A job that runs RDoculous's code, or a gem's, could push what it likes.
  def test_only_cutter_s_workflows_may_write_to_the_repository = assert_equal CALLS, CALLS | JOBS.select { it.dig("permissions", "contents") == "write" }

  # With a build-cop key in the settings file, the build cop ignores its inputs,
  # and Cutter starts the per-push workflow on each commit it writes.
  def test_the_build_cop_follows_gate_and_a_release_starts_no_run_of_it
    refute_includes YAML.safe_load_file(File.join(ROOT, ".config/cutter.yml")), "build-cop"
    assert_equal "gate.yml", BUILD_COP.dig("with", "per-push-workflow")
  end
end
