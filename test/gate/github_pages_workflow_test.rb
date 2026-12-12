# frozen_string_literal: true

require "open3"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

# The workflow that projects call installs the release of RDoculous whose tag
# points at the commit of the workflow that the caller pinned. Each test runs
# the step that finds it, as YAML parses it and as GitHub runs a bash step,
# with a git first on PATH that lists the given tags as git ls-remote does.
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

  private def find_release(*tags)
    output, status = run_step(*tags)

    assert_predicate status, :success?, output
    File.read(output_file)[/\Aversion=(.+)\n\z/, 1]
  end

  private def run_step(*tags)
    File.write(File.join(@folder, "tags"), tags.map { "#{it}\n" }.join)
    File.write(File.join(@folder, "git"), %(#!/bin/sh\n[ "$*" = "ls-remote --tags https://github.com/setdef/RDoculous.git" ] && exec cat "#{@folder}/tags"\nexit 2\n))
    File.chmod(0o755, File.join(@folder, "git"))
    File.write(output_file, "")
    Open3.capture2e(environment, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", STEP.fetch("run"))
  end

  private def output_file = File.join(@folder, "output")

  private def environment = PINNED_WORKFLOW.merge("PATH" => "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}", "GITHUB_OUTPUT" => output_file)
end
