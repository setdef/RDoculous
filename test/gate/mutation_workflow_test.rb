# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

# Mutation testing takes hours of a runner, so it runs once a week, and nothing
# waits for it (docs/contributors/releasing.md).
class MutationWorkflowTest < Minitest::Test
  WORKFLOWS = File.expand_path("../../.github/workflows", __dir__)
  WORKFLOW = YAML.safe_load_file(File.join(WORKFLOWS, "mutation.yml"))
  VERIFY, REPORT = WORKFLOW.fetch("jobs").values_at("verify", "report")
  STEP = VERIFY["steps"].find { it["run"]&.include?("rake") }
  RUN_URL = "https://github.com/setdef/RDoculous/actions/runs/42"

  MISS = <<~LOG
    [FalselyAccepted] MethodExpression
    lib/rdoculous/teapot.rb:23:29
    -         def cups = @cups.flatten.sum
    +         def cups = @cups.sum
    Ran this red rabbit through every poka-yoke.

  LOG
  MISSED = "Miss rate 0.54%, in the green zone.\n"
  LOG = "All poka-yokes\n  ✘ test_pours (control of 0)\n\n#{MISS}Ran 118.62 poka-yokes per red rabbit on average.\nAll files |  0.54 |\n#{MISSED}".freeze

  # LOG and STATUS stand in for what pym prints and for how rake ends.
  MISE = <<~SH
    #!/bin/sh
    printf '%s\\n' "$*" >>"$CALLS"
    cat "$LOG"
    exit "$STATUS"
  SH

  # OPEN_ISSUE stands in for what gh api prints after its --jq filter.
  GH = <<~SH
    #!/bin/sh
    printf '%s\\n' "$*" >>"$CALLS"
    [ "$1" = api ] && cat "$OPEN_ISSUE"
    exit 0
  SH

  def setup
    @folder = Dir.mktmpdir("rdoculous-mutation-workflow-test-")
    { "gh" => GH, "mise" => MISE }.each do |name, script|
      File.write(File.join(@folder, name), script)
      File.chmod(0o755, File.join(@folder, name))
    end
    File.write(calls_file, "")
  end

  def teardown = FileUtils.rm_rf(@folder)

  # YAML 1.1 reads the key `on` as true.
  def test_a_weekly_schedule_starts_it_and_nothing_else_does
    triggers = WORKFLOW.fetch(true)

    assert_equal %w[schedule], triggers.keys
    assert_equal 1, triggers["schedule"].size
    assert_match(/\A\d+ \d+ \* \* [0-6]\z/, triggers.dig("schedule", 0, "cron"))
  end

  def test_running_its_jobs_again_verifies_nothing
    assert_equal "${{ github.run_attempt == '1' }}", VERIFY["if"]
    assert_equal "${{ always() && needs.verify.result != 'skipped' }}", REPORT["if"]
  end

  def test_no_other_workflow_runs_it
    others = Dir.children(WORKFLOWS) - %w[mutation.yml]
    commands = others.flat_map { YAML.safe_load_file(File.join(WORKFLOWS, it)).fetch("jobs").values }.flat_map { it.fetch("steps", []) }.filter_map { it["run"] }

    refute_empty commands
    assert_empty commands.grep(/\bpym\b/)
  end

  def test_runs_every_shard_once_and_one_at_a_time
    shards = VERIFY.dig("strategy", "matrix", "shard")

    assert_equal (1..(shards.size)).to_a, shards
    assert_equal 1, VERIFY.dig("strategy", "max-parallel")
    assert_equal({ "SHARD" => "${{ matrix.shard }}", "SHARDS" => "${{ strategy.job-total }}" }, STEP["env"])
  end

  def test_verifies_the_job_s_shard
    verify("Miss rate 0.00%, in the green zone.\n", 0)

    assert_equal ["x -- bundle exec rake pym[2,4]"], calls
  end

  def test_a_shard_with_a_miss_passes_and_keeps_the_miss
    output, status = verify(LOG, 1)

    assert_predicate status, :success?, output
    assert_equal MISS + MISSED, File.read(File.join(@folder, "reports/mutation/misses-2.txt"))
    assert_equal LOG, File.read(File.join(@folder, "reports/mutation/log-2.txt"))
  end

  def test_a_shard_without_a_miss_passes_and_keeps_none
    output, status = verify("Miss rate 0.00%, in the green zone.\n", 0)

    assert_predicate status, :success?, output
    refute_path_exists File.join(@folder, "reports/mutation/misses-2.txt")
  end

  def test_a_shard_that_pym_couldn_t_finish_fails
    _, status = verify("", 1)

    refute_predicate status, :success?
  end

  def test_opens_an_issue_with_every_shard_s_misses
    output, status = report("success", misses: ["one\n", "two\n"])

    assert_predicate status, :success?, output
    create = calls.find { it.start_with?("issue create") }

    assert_includes create, "--body #{marker}\n"
    assert_includes create, "```diff\none\ntwo\n```"
    assert_includes create, RUN_URL
    refute_includes create, "couldn't finish"
  end

  def test_comments_on_the_open_issue_instead_of_opening_another
    output, status = report("success", misses: ["one\n"], open_issue: "7")

    assert_predicate status, :success?, output
    assert_equal 2, calls.size
    assert_match(/\Aissue comment 7 --body .*```diff\none\n```/m, calls.last)
  end

  def test_closes_the_open_issue_once_a_run_finds_nothing
    output, status = report("success", open_issue: "7")

    assert_predicate status, :success?, output
    assert_equal ["issue close 7 --comment The weekly run found nothing: #{RUN_URL}"], calls.drop(1)
  end

  def test_leaves_the_issues_alone_when_a_run_finds_nothing_and_none_is_open
    output, status = report("success")

    assert_predicate status, :success?, output
    assert_equal 1, calls.size
  end

  def test_an_unfinished_run_closes_nothing_and_says_so_in_the_issue
    ["", "7"].each { report("failure", open_issue: it) }

    create, comment = calls.grep_v(/\Aapi/)

    assert_match(/\Aissue create .*couldn't finish/m, create)
    assert_match(/\Aissue comment 7 .*couldn't finish/m, comment)
    refute_includes comment, "```"
  end

  def test_files_more_misses_than_an_issue_can_hold
    output, status = report("success", misses: ["+ a line of a miss\n" * 5000])

    assert_predicate status, :success?, output
    assert_operator calls.last.size, :<, 65_536
  end

  def test_looks_only_at_open_issues_that_github_actions_opened
    report("success")

    assert_includes calls.first, "repos/setdef/RDoculous/issues?state=open&creator=github-actions%5Bbot%5D"
    assert_includes calls.first, "startswith(\"#{marker}\")"
  end

  def test_says_on_standard_error_what_it_asks_github_before_it_asks
    output, = report("success", open_issue: "7")

    assert_includes output, "Listing the open issues of setdef/RDoculous"
    assert_includes output, "Closing issue 7 of setdef/RDoculous"
  end

  private def marker = REPORT["steps"].last.dig("env", "MARKER")

  private def verify(log, status)
    File.write(File.join(@folder, "log"), log)
    run_step(STEP, "LOG" => File.join(@folder, "log"), "STATUS" => status.to_s, "SHARD" => "2", "SHARDS" => "4")
  end

  private def report(result, misses: [], open_issue: "")
    FileUtils.mkdir_p(File.join(@folder, "logs"))
    misses.each.with_index(1) { |miss, shard| File.write(File.join(@folder, "logs", "misses-#{shard}.txt"), miss) }
    File.write(File.join(@folder, "open-issue"), open_issue.empty? ? "" : "#{open_issue}\n")
    run_step(REPORT["steps"].last, "RESULT" => result, "RUN_URL" => RUN_URL, "MARKER" => marker, "GH_REPO" => "setdef/RDoculous", "GITHUB_SHA" => "a" * 40, "OPEN_ISSUE" => File.join(@folder, "open-issue"))
  end

  # GitHub Actions runs bash with these flags.
  private def run_step(step, environment)
    path = "#{@folder}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}"
    Open3.capture2e(environment.merge("CALLS" => calls_file, "PATH" => path), "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", step.fetch("run"), chdir: @folder)
  end

  private def calls_file = File.join(@folder, "calls")

  private def calls = File.read(calls_file).split(/\n(?=issue |api )/).map(&:chomp)
end
