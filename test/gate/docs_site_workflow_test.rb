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

  # It answers with the tag of the newest release, and writes down how it was
  # called to start a workflow.
  GH = <<~SH
    #!/bin/sh
    [ "$*" = "api repos/setdef/RDoculous/releases/latest --jq .tag_name" ] && { echo v1.1.0; exit "$FOUND"; }
    printf '%s\\n' "$*" >"$CALL"
    exit "$STARTED"
  SH

  def setup
    @folder = Dir.mktmpdir("rdoculous-docs-site-workflow-test-")
    File.write(File.join(@folder, "gh"), GH)
    File.chmod(0o755, File.join(@folder, "gh"))
  end

  def teardown = FileUtils.rm_rf(@folder)

  # A patch of an older version is out then too, and its RDoculous is older.
  def test_the_newest_release_builds_the_site_whichever_is_out
    output, status = start

    assert_predicate status, :success?, output
    assert_equal "workflow run docs-site.yml --ref v1.1.0\n", File.read(call_file)
  end

  def test_the_job_fails_when_github_doesn_t_start_the_site = refute_predicate start(started: 1).last, :success?

  def test_starts_nothing_when_github_doesn_t_say_which_release_is_the_newest
    refute_predicate start(found: 1).last, :success?
    refute_path_exists call_file
  end

  def test_says_on_standard_error_what_it_asks_github_before_it_asks = assert_match(%r{Asking GitHub for the newest release of setdef/RDoculous\n.*Starting docs-site.yml of setdef/RDoculous at v1.1.0}m, start.first)

  def test_every_release_starts_the_site = assert_equal "${{ needs.release.outputs.published == 'true' }}", START["if"]

  # The job can start workflows, so it runs none of the repository's code.
  def test_the_job_that_starts_the_site_checks_nothing_out
    assert_equal({ "contents" => "read", "actions" => "write" }, START["permissions"])
    assert_equal [STEP], START["steps"]
    refute_includes STEP, "uses"
  end

  # github-pages.yml installs the release whose tag is on its caller's commit.
  # YAML 1.1 reads the key `on` as true.
  def test_the_site_is_built_at_the_commit_the_workflow_runs_at
    assert_equal %w[workflow_dispatch], SITE.fetch(true).keys
    assert_equal "./.github/workflows/github-pages.yml", SITE.dig("jobs", "docs", "uses")
  end

  private def call_file = File.join(@folder, "call")

  # GitHub Actions runs bash with these flags.
  private def start(found: 0, started: 0)
    environment = { "GH_REPO" => "setdef/RDoculous", "CALL" => call_file, "FOUND" => found.to_s, "STARTED" => started.to_s, "PATH" => "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}" }
    Open3.capture2e(environment, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", STEP.fetch("run"))
  end
end
