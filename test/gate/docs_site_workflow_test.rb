# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

# CI has the release that it published build the docs site, in a workflow that
# no release waits for (docs/contributors/releasing.md).
class DocsSiteWorkflowTest < Minitest::Test
  WORKFLOWS = File.expand_path("../../.github/workflows", __dir__)
  SITE = YAML.safe_load_file(File.join(WORKFLOWS, "docs-site.yml"))
  START = YAML.safe_load_file(File.join(WORKFLOWS, "ci.yml")).dig("jobs", "docs")
  STEP = START["steps"].fetch(0)

  # It writes down how it was called.
  GH = %(#!/bin/sh\nprintf '%s\\n' "$*" >"$CALL"\nexit "$STATUS"\n)

  def setup
    @folder = Dir.mktmpdir("rdoculous-docs-site-workflow-test-")
    File.write(File.join(@folder, "gh"), GH)
    File.chmod(0o755, File.join(@folder, "gh"))
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_ci_starts_the_site_at_the_tag_of_the_release
    output, status = start(0)

    assert_predicate status, :success?, output
    assert_equal "workflow run docs-site.yml --ref v0.4.0\n", File.read(File.join(@folder, "call"))
    assert_equal "${{ needs.release.outputs.tag }}", STEP.dig("env", "TAG")
  end

  def test_the_job_fails_when_github_doesn_t_start_the_site = refute_predicate start(1).last, :success?

  def test_says_on_standard_error_what_it_asks_github_before_it_asks = assert_includes start(0).first, "Starting docs-site.yml of setdef/RDoculous at v0.4.0"

  # The run for the tag v1.0.0 releases 1.0.0. A release/ branch's releases are
  # older than trunk's.
  def test_a_release_from_trunk_or_of_1_0_0_starts_the_site = assert_equal "${{ !startsWith(github.ref, 'refs/heads/release/') && needs.release.outputs.published == 'true' }}", START["if"]

  # The job can start workflows, so it runs none of the repository's code.
  def test_the_job_that_starts_the_site_checks_nothing_out
    assert_equal({ "actions" => "write" }, START["permissions"])
    assert_equal [STEP], START["steps"]
    refute_includes STEP, "uses"
  end

  # github-pages.yml installs the release whose tag is on its caller's commit.
  # YAML 1.1 reads the key `on` as true.
  def test_the_site_is_built_at_the_commit_the_workflow_runs_at
    assert_equal %w[workflow_dispatch], SITE.fetch(true).keys
    assert_equal "./.github/workflows/github-pages.yml", SITE.dig("jobs", "docs", "uses")
  end

  # GitHub Actions runs bash with these flags.
  private def start(status)
    environment = { "TAG" => "v0.4.0", "GH_REPO" => "setdef/RDoculous", "CALL" => File.join(@folder, "call"), "STATUS" => status.to_s, "PATH" => "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}" }
    Open3.capture2e(environment, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", STEP.fetch("run"))
  end
end
