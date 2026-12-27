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

  # What Cutter's proven-commit workflow outputs for a commit that someone
  # wrote, and for each kind of commit that Cutter writes, once its parent's
  # run has passed.
  ANY = { "github.ref_type" => "branch", "needs.proven.outputs.proven" => "false", "needs.proven.outputs.kind" => "" }.freeze
  VERSION = ANY.merge("needs.proven.outputs.proven" => "true", "needs.proven.outputs.kind" => "version").freeze
  RECORD = ANY.merge("needs.proven.outputs.proven" => "true", "needs.proven.outputs.kind" => "record").freeze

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

  def test_a_commit_that_someone_wrote_passes_the_gate_and_builds_the_apps = assert_equal [true, true, true], work(ANY)

  def test_a_version_that_cutter_writes_builds_the_apps_which_state_it = assert_equal [false, true, true], work(VERSION)

  def test_a_release_that_cutter_records_does_nothing_again = assert_equal [false, false, false], work(RECORD)

  def test_the_tag_that_ci_refuses_does_nothing_again = assert_equal [false, false, false], work(ANY.merge("github.ref_type" => "tag"))

  # Cutter names 1.0.0 in a branch's run too, for a commit that the tag is on,
  # and leaves the release to the tag's run.
  def test_a_1_0_0_tag_fails_its_run_and_not_the_run_of_the_branch
    checks = [%w[tag 1.0.0], %w[branch 1.0.0], %w[branch 1.0.1], ["branch", ""]].map do |type, version|
      value(JOBS.dig("zero", "steps", 0, "if"), "github.ref_type" => type, "needs.version.outputs.version" => version)
    end

    assert_equal [true, false, true, true], checks
  end

  def test_the_version_check_refuses_1_0_0_and_later = assert_equal [true, true, false, false], ["", "0.13.0", "1.0.0", "1.0.1"].map { check_version(it) }

  # Cutter releases nothing when one failed, but only a job in the needs has
  # surely ended by then.
  def test_the_release_waits_for_every_job_before_it = assert_equal (JOBS.keys - %w[release docs docs-issue]).sort, JOBS.dig("release", "needs").sort

  def test_the_docs_site_is_built_by_the_release_that_the_run_published = assert_equal({ "commit" => "${{ needs.release.outputs.commit }}" }, JOBS.dig("docs", "with"))

  # Whether a run does the gate, the apps, and the macOS app.
  private def work(context)
    app, mac_app = JOBS.values_at("app", "mac-app").each { assert_includes Array(it["needs"]), "proven" }
    gate = app["steps"].find { it["name"] == "Run the gate" }

    builds = value(app["if"], context)
    [builds && value(gate["if"], context), builds, value(mac_app["if"], context)]
  end

  # GitHub Actions runs bash with these flags.
  private def check_version(version) = Open3.capture2e({ "VERSION" => version }, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", JOBS.dig("zero", "steps", 0, "run")).last.success?

  private def group(context) = WORKFLOW.dig("concurrency", "group").gsub(/\$\{\{.*?\}\}/) { value(it, context) }

  private def value(expression, context) = Expression.new(expression[/\A\$\{\{(.+)\}\}\z/, 1], context).value
end
