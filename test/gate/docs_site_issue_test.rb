# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

# When CI's Docs site job fails, the job after it opens an issue with a link
# to the run, or comments on the one still open, and when a later attempt or
# release publishes the site, it closes that issue. Each test runs the job's
# step as YAML parses it and as GitHub runs a bash step, with a gh first on
# PATH that logs each call and prints the open issue it is given, as gh api
# prints it through the step's --jq filter.
class DocsSiteIssueTest < Minitest::Test
  CI = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))
  JOB = CI.dig("jobs", "docs-issue")
  RUN_URL = "https://github.com/setdef/RDoculous/actions/runs/42/attempts/2"

  GH = <<~SH
    #!/bin/sh
    printf '%s\\n' "$*" >>"$CALLS"
    [ "$1" = api ] && cat "$OPEN_ISSUE"
    exit 0
  SH

  def setup
    @folder = Dir.mktmpdir("rdoculous-docs-site-issue-test-")
    File.write(File.join(@folder, "gh"), GH)
    File.chmod(0o755, File.join(@folder, "gh"))
    File.write(calls_file, "")
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_opens_an_issue_that_links_the_run_when_the_site_failed_to_publish
    output, status = run_step("failure")

    assert_predicate status, :success?, output
    create = calls.find { it.start_with?("issue create") }

    assert_includes create, "--title CI couldn't publish RDoculous's docs site"
    assert_includes create, "--body #{marker}\n"
    assert_includes create, "v0.4.0"
    assert_includes create, RUN_URL
  end

  def test_looks_only_at_open_issues_that_github_actions_opened
    run_step("failure")

    assert_includes calls.first, "repos/setdef/RDoculous/issues?state=open&creator=github-actions%5Bbot%5D"
    assert_includes calls.first, "startswith(\"#{marker}\")"
  end

  def test_comments_on_the_open_issue_instead_of_opening_another
    output, status = run_step("failure", open_issue: "7")

    assert_predicate status, :success?, output
    assert_equal ["issue comment 7 --body CI couldn't publish the docs site of v0.4.0: #{RUN_URL}"], calls.drop(1)
  end

  def test_closes_the_open_issue_once_the_site_is_published
    output, status = run_step("success", open_issue: "7")

    assert_predicate status, :success?, output
    assert_equal ["issue close 7 --comment CI published the docs site of v0.4.0: #{RUN_URL}"], calls.drop(1)
  end

  def test_leaves_the_issues_alone_when_the_site_is_published_and_none_is_open
    output, status = run_step("success")

    assert_predicate status, :success?, output
    assert_equal 1, calls.size
  end

  def test_says_on_standard_error_what_it_asks_github_before_it_asks
    output, = run_step("failure", open_issue: "7")

    assert_includes output, "Listing the open issues of setdef/RDoculous"
    assert_includes output, "Commenting on issue 7 of setdef/RDoculous"
  end

  def test_runs_after_the_docs_site_job_only_when_that_job_failed_or_succeeded
    assert_equal %w[release docs], JOB["needs"]
    assert_equal "${{ !cancelled() && (needs.docs.result == 'failure' || needs.docs.result == 'success') }}", JOB["if"]
    assert_equal({ "issues" => "write" }, JOB["permissions"])
  end

  private def marker = JOB.dig("steps", 0, "env", "MARKER")

  private def run_step(result, open_issue: "")
    File.write(File.join(@folder, "open-issue"), open_issue.empty? ? "" : "#{open_issue}\n")
    Open3.capture2e(environment(result), "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", JOB.dig("steps", 0, "run"))
  end

  private def environment(result) = {
    "RESULT" => result,
    "TAG" => "v0.4.0",
    "RUN_URL" => RUN_URL,
    "MARKER" => marker,
    "GH_REPO" => "setdef/RDoculous",
    "CALLS" => calls_file,
    "OPEN_ISSUE" => File.join(@folder, "open-issue"),
    "PATH" => "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}",
  }

  private def calls_file = File.join(@folder, "calls")

  private def calls = File.read(calls_file).split(/\n(?=issue |api )/).map(&:chomp)
end
