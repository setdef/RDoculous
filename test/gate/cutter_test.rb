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

  # Each release of cutter lint checks by the rules of that release, and finds by
  # itself workflows whose pins differ. An editor reads the schema.
  def test_the_gate_and_the_editors_check_by_the_release_that_the_workflows_pin
    release = CALLS.first["uses"].split("@").last

    assert_includes File.read(File.join(ROOT, "mise.toml")), %([tools."github:setdef/Cutter"]\nversion = "#{release.delete_prefix('v')}"\n)
    assert_includes File.readlines(File.join(ROOT, ".config/cutter.yml")).first, "/setdef/Cutter/#{release}/schema/"
  end

  # A job that runs RDoculous's code, or a gem's, could push what it likes.
  def test_only_cutter_s_workflows_may_write_to_the_repository = assert_equal CALLS, CALLS | JOBS.select { it.dig("permissions", "contents") == "write" }

  # A red run of CI can cover several commits, and one of Gate shows which broke
  # trunk.
  def test_the_build_cop_follows_ci_and_gate
    assert_equal "ci.yml", BUILD_COP.dig("with", "workflow")
    assert_equal "gate.yml", SETTINGS.fetch("per-push-workflow")
  end
end
