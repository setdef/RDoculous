# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "tmpdir"
require_relative "../test_helper"
require_relative "../support/repository"

# A repository where bin/setup has installed the hooks, with a stand-in for
# Bundler that notes what a hook runs and exits with the status the test wants.
class GitHooksTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def setup
    @bin = Dir.mktmpdir("rdoculous-git-hooks-test-")
    @origin = Repository.new
    @origin.git("config", "receive.denyCurrentBranch", "ignore")
    @repository = Repository.new.write(".pre-commit-config.yaml" => File.read(File.join(ROOT, ".pre-commit-config.yaml")), "shop.rb" => "").commit
    @repository.git("remote", "add", "origin", @origin.root)
    @repository.git("push", "--quiet", "origin", "trunk")
    stand_in("mise", %([ "$3" != pre-commit ] || { shift 2; "$@"; }))
    stand_in("bundle", %(echo "$*" >> "#{@bin}/bundle.log"; exit "$(cat "#{@bin}/status")"))
    finish_with(0)
    run_here("bash", File.join(ROOT, "bin/setup"))
  end

  def teardown
    [@origin, @repository].each(&:delete)
    FileUtils.rm_rf(@bin)
  end

  def test_a_commit_runs_the_fast_tier
    @repository.write("shop.rb" => "1\n").git("add", "--all")
    output, status = git("commit", "--message", "Change")

    assert_predicate status, :success?, output
    assert_equal ["exec rake gate:fast"], bundled
  end

  # pre-commit has no file to give a hook then.
  def test_a_commit_that_only_deletes_a_file_runs_the_fast_tier
    @repository.git("rm", "--quiet", "shop.rb")
    output, status = git("commit", "--message", "Delete")

    assert_predicate status, :success?, output
    assert_equal ["exec rake gate:fast"], bundled
  end

  def test_a_push_runs_the_fast_tier
    @repository.write("shop.rb" => "1\n").commit
    output, status = git("push", "origin", "HEAD:trunk")

    assert_predicate status, :success?, output
    assert_equal ["exec rake gate:fast"], bundled
    assert_equal @repository.git("rev-parse", "HEAD"), @origin.git("rev-parse", "trunk")
  end

  def test_a_push_that_fails_the_fast_tier_after_a_rebase_never_reaches_the_remote
    theirs = commit_theirs
    @repository.write("shop.rb" => "1\n").commit
    output, status = git("pull", "--rebase", "origin", "trunk")

    assert_predicate status, :success?, output
    finish_with(1)
    output, status = git("push", "origin", "HEAD:trunk")

    refute_predicate status, :success?, output
    assert_equal ["exec rake gate:fast"], bundled
    assert_equal theirs, @origin.git("rev-parse", "trunk")
  end

  def test_a_push_that_only_deletes_a_file_runs_the_fast_tier
    @repository.git("rm", "--quiet", "shop.rb")
    @repository.commit
    output, status = git("push", "origin", "HEAD:trunk")

    assert_predicate status, :success?, output
    assert_equal ["exec rake gate:fast"], bundled
  end

  # The commit that someone else put on the remote's trunk.
  private def commit_theirs
    @origin.git("reset", "--quiet", "--hard")
    @origin.write("tea.rb" => "").commit.git("rev-parse", "trunk")
  end

  # pre-commit starts a script on Windows only when env finds its shell.
  private def stand_in(name, script)
    path = File.join(@bin, name)
    File.write(path, "#!/usr/bin/env sh\n#{script}\n")
    File.chmod(0o755, path)
  end

  private def finish_with(status) = File.write(File.join(@bin, "status"), status)

  private def bundled = File.readlines(File.join(@bin, "bundle.log"), chomp: true)

  private def git(*) = run_here("git", *Repository::IDENTITY, *)

  private def run_here(*)
    environment = { **Repository::ENV_FOR_GIT, "PATH" => "#{@bin}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}", "PRE_COMMIT_HOME" => @bin }
    Open3.capture2e(environment, *, chdir: @repository.root)
  end
end
