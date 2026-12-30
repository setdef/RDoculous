# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

class MacAppJobTest < Minitest::Test
  JOBS = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__)).fetch("jobs")
  JOB = JOBS.fetch("mac-app")
  DOWNLOAD = JOB["steps"].find { it["run"]&.include?("rake mac_gems") }

  # RUN_ID stands in for what gh api prints after its --jq filter.
  GH = <<~SH
    #!/bin/sh
    printf '%s\\n' "$*" >>"$CALLS"
    [ "$1" = api ] && [ -n "$RUN_ID" ] && echo "$RUN_ID"
    exit 0
  SH
  MISE = <<~SH
    #!/bin/sh
    [ "$*" = "x -- bundle exec rake mac_gems" ] && echo mac-gems-0123456789abcdef
  SH

  def setup
    @folder = Dir.mktmpdir("rdoculous-mac-app-test-")
    { "gh" => GH, "mise" => MISE }.each do |name, script|
      File.write(File.join(@folder, name), script)
      File.chmod(0o755, File.join(@folder, name))
    end
    File.write(calls_file, "")
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_downloads_the_gems_compiled_for_this_commit_to_where_fledge_reads_them
    output, status = download("42")

    assert_predicate status, :success?, output
    assert_includes calls.first, "repos/setdef/RDoculous/actions/artifacts?name=mac-gems-0123456789abcdef"
    assert_equal ["run download 42 --name mac-gems-0123456789abcdef --dir vendor/fledge"], calls.drop(1)
  end

  # A pull request from a fork can upload an artifact of any name.
  def test_takes_no_gems_from_a_run_for_a_fork_s_commit
    download("42")

    assert_includes calls.first, ".workflow_run.head_repository_id == .workflow_run.repository_id"
  end

  def test_stops_when_no_run_of_macos_yml_compiled_the_gems_of_this_commit
    output, status = download("")

    refute_predicate status, :success?
    assert_includes output, "::error title=No gems compiled for macOS::"
    assert_equal 1, calls.size
  end

  def test_says_on_standard_error_what_it_asks_github_before_it_asks
    output, = download("42")

    assert_match(/Looking for .*mac-gems-0123456789abcdef.*Downloading/m, output)
  end

  def test_a_release_waits_for_the_app_and_publishes_it
    upload = JOB["steps"].last["with"]

    assert_equal ["app-arm64-darwin", %w[build/dist/rdoculous-arm64-darwin.tar.gz build/dist/rdoculous-*.gem]], [upload["name"], upload["path"].split]
    %w[collect release].each { assert_includes JOBS.dig(it, "needs"), "mac-app" }
  end

  private def download(run)
    environment = { "GH_REPO" => "setdef/RDoculous", "CALLS" => calls_file, "RUN_ID" => run, "PATH" => "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}" }
    # GitHub Actions runs bash with these flags.
    Open3.capture2e(environment, "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", DOWNLOAD.fetch("run"))
  end

  private def calls_file = File.join(@folder, "calls")

  private def calls = File.readlines(calls_file, chomp: true)
end
