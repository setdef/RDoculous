# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require_relative "../test_helper"

# GitHub often has no macOS runner free, so macOS runs in a workflow that
# nothing waits for (docs/contributors/releasing.md).
class MacosWorkflowTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def self.load(name) = YAML.safe_load_file(File.join(ROOT, ".github/workflows", name))

  # YAML 1.1 reads the key `on` as true.
  def test_runs_weekly_and_when_a_maintainer_starts_it_and_for_nothing_else
    triggers = self.class.load("macos.yml").fetch(true)

    assert_equal %w[schedule workflow_dispatch], triggers.keys
    assert_match(/\A\d+ \d+ \* \* [0-6]\z/, triggers.fetch("schedule").fetch(0).fetch("cron"))
  end

  def test_no_job_that_a_push_or_a_release_waits_for_runs_on_macos
    jobs = %w[ci.yml gate.yml github-pages.yml].flat_map { self.class.load(it).fetch("jobs").values }
    runners = jobs.flat_map { [it["runs-on"], *it.dig("strategy", "matrix", "include")&.map { |row| row["runner"] }] }

    assert_empty runners.grep(/macos/i)
  end

  def test_uploads_the_gems_it_compiled_once_the_app_has_run_with_them
    steps = self.class.load("macos.yml").dig("jobs", "app", "steps")
    order = ["fledge vendor", "fledge build", '"${app}" build', "rake mac_gems"].map { |command| steps.index { it["run"]&.include?(command) } }

    assert_equal order.compact.sort, order
    assert_equal({ "name" => "${{ steps.gems.outputs.name }}", "path" => "vendor/fledge" }, steps.last["with"].slice("name", "path"))
  end

  def test_the_build_cop_doesn_t_follow_it
    followed = self.class.load("build-cop.yml").fetch(true).dig("workflow_run", "workflows")
    settings = YAML.safe_load_file(File.join(ROOT, ".config/cutter.yml"))

    refute_includes followed, self.class.load("macos.yml").fetch("name")
    refute_equal "macos.yml", settings.dig("build-cop", "per-push-workflow")
  end
end
