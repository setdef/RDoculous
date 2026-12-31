# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require_relative "../test_helper"

# CI does its work once for what a release ships
# (docs/contributors/releasing.md).
class CIWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))
  JOBS = WORKFLOW.fetch("jobs")

  # YAML 1.1 reads the key `on` as true.
  def test_1_0_0_is_the_one_tag_that_starts_a_run = assert_equal %w[v1.0.0], WORKFLOW.fetch(true).dig("push", "tags")

  # Cutter releases nothing from a run in which GitHub skipped a job, that of the
  # tag v1.0.0 included, and a commit that breaks an app turns trunk red without
  # asking for a release.
  def test_no_run_skips_a_job_that_the_release_waits_for = assert_empty JOBS.slice(*JOBS.dig("release", "needs")).select { |_, job| job.key?("if") }.keys

  def test_every_run_passes_the_gate = refute_includes JOBS.dig("app", "steps").find { it["name"] == "Run the gate" }, "if"

  # A step past its limit fails, and Cutter's build cop finds the commit at fault.
  # One that runs until its job's limit has the job canceled, which tells the
  # build cop nothing.
  def test_a_step_that_hangs_fails_before_its_job_is_canceled
    jobs = [WORKFLOW, YAML.safe_load_file(File.expand_path("../../.github/workflows/gate.yml", __dir__))].flat_map { it["jobs"].values }
    limits = jobs.flat_map { |job| job.fetch("steps", []).select { it["run"]&.match?(/\b(?:mise|docker|curl|gh|env -i|setup)\b/) }.map { [it["name"], it["timeout-minutes"], job["timeout-minutes"]] } }

    assert_empty(limits.reject { |_, step, job| step && step < job })
  end

  # Without the ref, a job tests or builds the commit before Cutter's, whose
  # files state the version before, and nothing fails.
  def test_each_job_before_the_release_checks_out_the_commit_that_cutter_tags
    checkouts = JOBS.slice(*JOBS.dig("release", "needs")).transform_values { |job| job.fetch("steps", []).select { it["uses"]&.start_with?("actions/checkout@") } }
    working = checkouts.reject { |_, steps| steps.empty? }

    assert_equal %w[app mac-app], working.keys
    assert_equal ["${{ needs.prepare.outputs.commit }}"], working.values.flatten.map { it.dig("with", "ref") }.uniq
    working.each_key { assert_includes Array(JOBS.dig(it, "needs")), "prepare" }
  end

  # Cutter releases nothing when one failed, but only a job in the needs has
  # surely ended by then.
  def test_the_release_waits_for_every_job_before_it = assert_equal (JOBS.keys - %w[release docs rubygems]).sort, JOBS.dig("release", "needs").sort

  # A condition that read anything else, such as a variable of the repository,
  # could keep a release off RubyGems.org without a word.
  def test_the_gems_of_each_release_go_to_rubygems_org = assert_equal "${{ needs.release.outputs.published == 'true' }}", JOBS.dig("rubygems", "if")
end
