# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "yaml"
require_relative "../test_helper"

# CI does its work once for what a release ships
# (docs/contributors/releasing.md).
class CIWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))
  JOBS = WORKFLOW.fetch("jobs")
  PUSH = { "github.ref" => "refs/heads/trunk", "github.event_name" => "push", "github.actor" => "someone", "github.run_id" => "42", "github.run_attempt" => "1" }.freeze
  STARTED = PUSH.merge("github.event_name" => "workflow_dispatch").freeze

  # A GitHub Actions expression, whose operators work as Ruby's do on the values
  # that these expressions compare.
  class Expression
    def initialize(text, context) = @ruby = text.gsub(/\bgithub\.[\w.]+/) { context.fetch(it).inspect }

    def value = instance_eval(@ruby, __FILE__, __LINE__)

    private def format(text, *values) = text.gsub(/\{(\d)\}/) { values.fetch(Integer(it[1])) }
  end

  # YAML 1.1 reads the key `on` as true.
  def test_no_tag_that_cutter_makes_starts_a_run = assert_equal %w[v1.0.0], WORKFLOW.fetch(true).dig("push", "tags")

  def test_a_run_that_cutter_starts_takes_the_place_of_the_push_that_waits = assert_equal group(PUSH), group(STARTED.merge("github.actor" => "github-actions[bot]"))

  def test_no_push_takes_the_place_of_a_run_that_a_person_starts_or_of_a_rerun
    assert_equal "ci-refs/heads/trunk-42-1", group(STARTED)
    assert_equal "ci-refs/heads/trunk-42-2", group(PUSH.merge("github.run_attempt" => "2"))
  end

  # Each app is built from the commit that Cutter tags, and in every run, so that
  # a commit that breaks one turns trunk red without asking for a release.
  def test_every_run_for_a_branch_passes_the_gate_and_builds_the_apps
    app, mac_app = JOBS.values_at("app", "mac-app")

    assert_equal [true, true], [app, mac_app].map { value(it["if"], "github.ref_type" => "branch") }
    refute_includes app["steps"].find { it["name"] == "Run the gate" }, "if"
  end

  def test_the_tag_that_ci_refuses_starts_no_other_work = assert_equal [false, false], JOBS.values_at("app", "mac-app").map { value(it["if"], "github.ref_type" => "tag") }

  # Without the ref, a job tests or builds the commit before Cutter's, whose
  # files state the version before, and nothing fails.
  def test_each_job_before_the_release_checks_out_the_commit_that_cutter_tags
    checkouts = JOBS.slice(*JOBS.dig("release", "needs")).transform_values { |job| job.fetch("steps", []).select { it["uses"]&.start_with?("actions/checkout@") } }
    working = checkouts.reject { |_, steps| steps.empty? }

    assert_equal %w[app mac-app], working.keys
    assert_equal ["${{ needs.prepare.outputs.commit }}"], working.values.flatten.map { it.dig("with", "ref") }.uniq
    working.each_key { assert_includes Array(JOBS.dig(it, "needs")), "prepare" }
  end

  def test_the_version_check_reads_what_the_run_would_release = assert_equal "${{ needs.prepare.outputs.version }}", JOBS.dig("zero", "steps", 0, "env", "VERSION")

  def test_the_version_check_refuses_1_0_0_and_later = assert_equal [true, true, false, false], ["", "0.13.0", "1.0.0", "1.0.1"].map { check_version(it) }

  # Cutter releases nothing when one failed, but only a job in the needs has
  # surely ended by then.
  def test_the_release_waits_for_every_job_before_it = assert_equal (JOBS.keys - %w[release docs rubygems]).sort, JOBS.dig("release", "needs").sort

  # Until RubyGems.org trusts the job, Cutter would file an issue for each
  # release. GitHub gives an empty text for a variable that nobody has set.
  def test_no_gem_goes_to_rubygems_org_before_the_maintainer_turns_it_on
    pushes = [%w[true true], ["true", ""], %w[false true]].map do |published, variable|
      Expression.new(JOBS.dig("rubygems", "if")[/\A\$\{\{(.+)\}\}\z/, 1].gsub("needs.release.outputs.published", published.inspect).gsub("vars.RUBYGEMS", variable.inspect), {}).value
    end

    assert_equal [true, false, false], pushes
  end

  # GitHub Actions runs bash with these flags.
  private def check_version(version) = Open3.capture2e({ "VERSION" => version }, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", JOBS.dig("zero", "steps", 0, "run")).last.success?

  private def group(context) = WORKFLOW.dig("concurrency", "group").gsub(/\$\{\{.*?\}\}/) { value(it, context) }

  private def value(expression, context) = Expression.new(expression[/\A\$\{\{(.+)\}\}\z/, 1], context).value
end
