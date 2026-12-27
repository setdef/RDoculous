# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "yaml"
require_relative "../test_helper"

# One run of CI tests, builds, and releases one commit
# (docs/contributors/releasing.md).
class CIWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))
  JOBS = WORKFLOW.fetch("jobs")
  PUSH = { "github.ref" => "refs/heads/trunk", "github.event_name" => "push", "github.actor" => "someone", "github.run_id" => "42", "github.run_attempt" => "1" }.freeze
  STARTED = PUSH.merge("github.event_name" => "workflow_dispatch").freeze

  # What Cutter's workflows output for a commit that someone wrote, when there
  # is nothing to release, and for a record commit of Cutter's, once its
  # parent's run has passed.
  WRITTEN = { "github.ref_type" => "branch", "needs.proven.outputs.proven" => "false", "needs.cut.outputs.commit" => "" }.freeze
  RECORD = WRITTEN.merge("needs.proven.outputs.proven" => "true").freeze
  RELEASE = { "needs.cut.outputs.commit" => "1" * 40 }.freeze

  # A GitHub Actions expression, whose operators work as Ruby's do on the values
  # that these expressions compare.
  class Expression
    def initialize(text, context) = @ruby = text.gsub(/\b(?:github|needs)\.[\w.]+/) { context.fetch(it).inspect }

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

  # A commit that breaks an app turns trunk red whether or not its run releases.
  def test_a_commit_that_someone_wrote_has_its_apps_built = assert_equal [true, true], [builds?(WRITTEN), builds?(WRITTEN.merge(RELEASE))]

  # A record commit's run releases what a run that ended close to another left
  # to it.
  def test_a_record_commit_has_its_apps_built_only_for_a_release = assert_equal [false, true], [builds?(RECORD), builds?(RECORD.merge(RELEASE))]

  # Cutter's cut workflow outputs the commit that a tag is on.
  def test_the_tag_that_ci_refuses_has_no_app_built = refute builds?(WRITTEN.merge(RELEASE, "github.ref_type" => "tag"))

  def test_every_app_that_ci_runs_is_built_from_code_that_passed_the_gate
    steps = JOBS.dig("app", "steps")
    gate, *builds = ["Run the gate", "Build the app", "Build the app in the image"].map { |name| steps.index { it["name"] == name } }

    refute_includes steps.fetch(gate), "if"
    assert_operator gate, :<, builds.min
  end

  # Without the ref, a job takes the run's commit, whose files state the version
  # before, and Cutter would publish its files as the next one's.
  def test_every_job_takes_the_commit_that_the_run_releases
    checkouts = JOBS.transform_values { |job| Array(job["steps"]).select { it["uses"]&.start_with?("actions/checkout@") } }.reject { |_, steps| steps.empty? }

    assert_equal %w[app mac-app], checkouts.keys
    assert_equal ["${{ needs.cut.outputs.commit }}"], checkouts.values.flatten.map { it.dig("with", "ref") }.uniq
    checkouts.each_key { assert_includes JOBS.dig(it, "needs"), "cut" }
  end

  # Cutter releases nothing when one failed, but only a job in the needs has
  # surely ended by then.
  def test_the_release_waits_for_every_job_before_it = assert_equal (JOBS.keys - %w[release docs docs-issue]).sort, JOBS.dig("release", "needs").sort

  def test_a_1_0_0_tag_fails_its_run
    results = ["", "0.13.0", "1.0.0", "1.0.1"].map { |version| check_version(version) }

    assert_equal [true, true, false, false], results
  end

  def test_the_docs_site_is_built_by_the_release_that_the_run_published = assert_equal({ "commit" => "${{ needs.release.outputs.commit }}" }, JOBS.dig("docs", "with"))

  # Whether a run builds the apps, the macOS app among them.
  private def builds?(context)
    results = JOBS.values_at("app", "mac-app").map { value(it["if"], context) }

    assert_equal 1, results.uniq.size
    results.first
  end

  # GitHub Actions runs bash with these flags.
  private def check_version(version) = Open3.capture2e({ "VERSION" => version }, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", JOBS.dig("zero", "steps", 0, "run")).last.success?

  private def group(context) = WORKFLOW.dig("concurrency", "group").gsub(/\$\{\{.*?\}\}/) { value(it, context) }

  private def value(expression, context) = Expression.new(expression[/\A\$\{\{(.+)\}\}\z/, 1], context).value
end
