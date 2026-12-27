# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

class GitHubPagesWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/github-pages.yml", __dir__))
  STEP = WORKFLOW.dig("jobs", "build", "steps").find { it["id"] == "release" }
  PINNED = "1111111111111111111111111111111111111111"
  OTHER = "2222222222222222222222222222222222222222"
  TAG_OBJECT = "3333333333333333333333333333333333333333"
  PINNED_WORKFLOW = { "WORKFLOW_REPOSITORY" => "setdef/RDoculous", "WORKFLOW_SHA" => PINNED }.freeze

  def setup = @folder = Dir.mktmpdir("rdoculous-github-pages-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_finds_an_annotated_release_tag_by_the_commit_it_points_at = assert_equal "0.2.0", find_release("#{TAG_OBJECT}\trefs/tags/v0.2.0", "#{PINNED}\trefs/tags/v0.2.0^{}")

  def test_finds_a_lightweight_release_tag = assert_equal("0.2.0", find_release("#{PINNED}\trefs/tags/v0.2.0"))

  def test_leaves_out_tags_of_other_commits = assert_equal("0.2.0", find_release("#{OTHER}\trefs/tags/v0.3.0", "#{PINNED}\trefs/tags/v0.2.0"))

  def test_leaves_out_tags_that_name_no_release = assert_equal "0.2.0", find_release("#{PINNED}\trefs/tags/v0.3.0-rc.1", "#{PINNED}\trefs/tags/docs", "#{PINNED}\trefs/tags/v0.2.0")

  def test_takes_the_newest_of_two_releases_at_one_commit = assert_equal "0.10.0", find_release("#{PINNED}\trefs/tags/v0.10.0", "#{PINNED}\trefs/tags/v0.9.1")

  def test_fails_when_no_release_tag_points_at_the_commit
    output, status = run_step("#{OTHER}\trefs/tags/v0.2.0", "#{PINNED}\trefs/tags/docs")

    refute_predicate status, :success?
    assert_includes output, "::error title=Not a release of RDoculous::No release tag of setdef/RDoculous points at #{PINNED}"
    assert_empty File.read(output_file)
  end

  # RDoculous's CI gives the commit. Every other caller leaves it out, and GitHub
  # then gives the script an empty text.
  def test_looks_for_the_release_on_the_commit_that_ci_gives = assert_equal "0.3.0", find_release("#{PINNED}\trefs/tags/v0.2.0", "#{OTHER}\trefs/tags/v0.3.0", commit: OTHER)

  def test_says_which_commit_that_ci_gave_has_no_release
    output, status = run_step("#{PINNED}\trefs/tags/v0.2.0", commit: OTHER)

    refute_predicate status, :success?
    assert_includes output, "::error title=Not a release of RDoculous::No release tag of setdef/RDoculous points at #{OTHER}, the commit input."
  end

  def test_stops_at_a_commit_input_that_is_no_full_sha = ["v0.2.0", OTHER[0, 7], "#{OTHER}2", "#{OTHER}\n#{OTHER}", "g" * 40, " "].each { assert_refused(it) }

  # GitHub pastes an expression's value into a script before bash reads it.
  def test_an_input_reaches_a_script_only_through_its_environment
    scripts = WORKFLOW.fetch("jobs").values.flat_map { it.fetch("steps") }.filter_map { it["run"] }

    assert_empty scripts.grep(/\$\{\{/)
    assert_equal "${{ inputs.commit }}", STEP.dig("env", "COMMIT")
  end

  # YAML 1.1 reads the key `on` as true.
  def test_a_project_can_leave_the_commit_out
    commit = WORKFLOW.fetch(true).dig("workflow_call", "inputs", "commit")

    assert_equal [false, "string", ""], commit.values_at("required", "type", "default")
  end

  private def assert_refused(commit)
    output, status = run_step("#{PINNED}\trefs/tags/v0.2.0", commit:)

    refute_predicate status, :success?, commit.inspect
    assert_equal "::error title=Not a commit::The commit input isn't the full SHA of a commit. It's for RDoculous's CI, so leave it out: the workflow installs the release that you pinned.\n", output
    assert_empty File.read(output_file)
  end

  private def find_release(*tags, commit: "")
    output, status = run_step(*tags, commit:)

    assert_predicate status, :success?, output
    File.read(output_file)[/\Aversion=(.+)\n\z/, 1]
  end

  private def run_step(*tags, commit: "")
    File.write(File.join(@folder, "tags"), tags.map { "#{it}\n" }.join)
    File.write(File.join(@folder, "git"), %(#!/bin/sh\n[ "$*" = "ls-remote --tags https://github.com/setdef/RDoculous.git" ] && exec cat "#{@folder}/tags"\nexit 2\n))
    File.chmod(0o755, File.join(@folder, "git"))
    File.write(output_file, "")
    # GitHub Actions runs bash with these flags.
    Open3.capture2e(environment.merge("COMMIT" => commit), "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", STEP.fetch("run"))
  end

  private def output_file = File.join(@folder, "output")

  private def environment = PINNED_WORKFLOW.merge("PATH" => "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}", "GITHUB_OUTPUT" => output_file)
end
