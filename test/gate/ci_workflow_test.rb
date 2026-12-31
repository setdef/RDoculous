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
  PUSH = { "github.ref" => "refs/heads/trunk", "github.event_name" => "push", "github.actor" => "someone", "github.run_id" => "42", "github.run_attempt" => "1" }.freeze
  STARTED = PUSH.merge("github.event_name" => "workflow_dispatch").freeze

  # A GitHub Actions expression, whose operators work as Ruby's do on the values
  # that these expressions compare.
  class Expression
    def initialize(text, context) = @ruby = text.gsub(/\b(?:github|needs|vars)\.[\w.]+/) { context.fetch(it).inspect }

    def value = instance_eval(@ruby, __FILE__, __LINE__)

    private def format(text, *values) = text.gsub(/\{(\d)\}/) { values.fetch(Integer(it[1])) }
  end

  # YAML 1.1 reads the key `on` as true.
  def test_1_0_0_is_the_one_tag_that_starts_a_run = assert_equal %w[v1.0.0], WORKFLOW.fetch(true).dig("push", "tags")

  def test_a_run_that_cutter_starts_takes_the_place_of_the_push_that_waits = assert_equal group(PUSH), group(STARTED.merge("github.actor" => "github-actions[bot]"))

  def test_no_push_takes_the_place_of_a_run_that_a_person_starts_or_of_a_rerun
    assert_equal "ci-refs/heads/trunk-42-1", group(STARTED)
    assert_equal "ci-refs/heads/trunk-42-2", group(PUSH.merge("github.run_attempt" => "2"))
  end

  # Cutter releases nothing from a run in which GitHub skipped a job, that of the
  # tag v1.0.0 included, and a commit that breaks an app turns trunk red without
  # asking for a release.
  def test_no_run_skips_a_job_that_the_release_waits_for = assert_empty JOBS.slice(*JOBS.dig("release", "needs")).select { |_, job| job.key?("if") }.keys

  def test_every_run_passes_the_gate = refute_includes JOBS.dig("app", "steps").find { it["name"] == "Run the gate" }, "if"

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

  # The context has nothing but the release's output, so a condition that reads
  # anything else, such as a variable of the repository, fails here.
  def test_the_gems_of_each_release_go_to_rubygems_org = assert_equal [true, false], %w[true false].map { value(JOBS.dig("rubygems", "if"), "needs.release.outputs.published" => it) }

  private def group(context) = WORKFLOW.dig("concurrency", "group").gsub(/\$\{\{.*?\}\}/) { value(it, context) }

  private def value(expression, context) = Expression.new(expression[/\A\$\{\{(.+)\}\}\z/, 1], context).value
end
