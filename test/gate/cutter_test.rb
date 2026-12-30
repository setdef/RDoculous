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
  SETTINGS = YAML.safe_load_file(File.join(ROOT, ".config/cutter.yml"))
  BUILD_COP = CALLS.find { it["uses"].include?("/build-cop.yml@") }

  # Each of Cutter's jobs reads what another one made.
  def test_every_call_pins_one_commit_of_cutter = assert_equal 1, CALLS.map { it["uses"].split("@").last }.uniq.size

  # A job that runs RDoculous's code, or a gem's, could push what it likes.
  def test_only_cutter_s_workflows_may_write_to_the_repository = assert_equal CALLS, CALLS | JOBS.select { it.dig("permissions", "contents") == "write" }

  # A red run of CI can cover several commits, and one of Gate shows which broke
  # trunk.
  def test_the_build_cop_follows_ci_and_gate
    assert_equal "ci.yml", BUILD_COP.dig("with", "workflow")
    assert_equal "gate.yml", SETTINGS.fetch("per-push-workflow")
  end

  # Below 1.0.0, Cutter brings a fix to an older version only where the settings
  # say so.
  def test_security_fixes_alone_reach_the_minor_version_before = assert_equal({ "before-1.0" => true, "fixed" => [] }, SETTINGS.fetch("backports"))
end
