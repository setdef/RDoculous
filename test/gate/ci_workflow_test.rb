# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require_relative "../test_helper"

# CI does its work once for what a release ships
# (docs/contributors/releasing.md).
class CIWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))
  PUSH = { "github.ref" => "refs/heads/trunk", "github.event_name" => "push", "github.actor" => "someone", "github.run_id" => "42", "github.run_attempt" => "1" }.freeze
  STARTED = PUSH.merge("github.event_name" => "workflow_dispatch").freeze

  # A GitHub Actions expression, whose operators work as Ruby's do on the values
  # that these expressions compare.
  class Expression
    def initialize(text, context) = @ruby = text.gsub(/\bgithub\.\w+/) { context.fetch(it).inspect }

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

  private def group(context) = WORKFLOW.dig("concurrency", "group").gsub(/\$\{\{.*?\}\}/) { value(it, context) }

  private def value(expression, context) = Expression.new(expression[/\A\$\{\{(.+)\}\}\z/, 1], context).value
end
