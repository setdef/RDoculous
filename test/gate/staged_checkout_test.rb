# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "tmpdir"
require_relative "../test_helper"

class StagedCheckoutTest < Minitest::Test
  STAGED_CHECKOUT = File.expand_path("../../tasks/site/staged_checkout.rb", __dir__)

  # The test run's RUBYOPT would load Bundler into the hook's Ruby.
  ENVIRONMENT = { "RUBYOPT" => nil }.freeze

  def setup
    @folder = Dir.mktmpdir("rdoculous-staged-checkout-test-")
    @repository = File.join(@folder, "repository")
    @checkout = File.join(@folder, "checkout")
    git(@folder, "init", "--quiet", "repository")
    write_hook
    commit_notes(@repository, "committed")
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_holds_the_files_a_commit_commits_without_their_unstaged_changes
    File.write(File.join(@repository, "notes.txt"), "staged")
    git(@repository, "add", "notes.txt")
    File.write(File.join(@repository, "notes.txt"), "unstaged")
    git(@repository, "commit", "--quiet", "--message", "Stage notes")

    assert_equal %w[staged staged], [File.read(File.join(@checkout, "notes.txt")), git(@checkout, "show", "HEAD:notes.txt")]
  end

  def test_holds_what_commit_all_commits_in_a_linked_worktree_and_leaves_its_index_whole
    worktree = File.join(@folder, "worktree")
    git(@repository, "worktree", "add", "--quiet", "-b", "work", worktree)
    File.write(File.join(worktree, "notes.txt"), "all")
    git(worktree, "commit", "--quiet", "--all", "--message", "Commit all notes")

    assert_equal %w[all all], [git(@checkout, "show", "HEAD:notes.txt"), git(worktree, "show", "HEAD:notes.txt")]
  end

  def test_leaves_out_a_file_added_with_intent_to_add
    File.write(File.join(@repository, "draft.md"), "draft")
    git(@repository, "add", "--intent-to-add", "draft.md")
    git(@repository, "commit", "--quiet", "--allow-empty", "--message", "Keep the draft out")

    assert_equal "notes.txt\n", git(@checkout, "ls-tree", "--name-only", "HEAD")
  end

  private def commit_notes(folder, text)
    File.write(File.join(folder, "notes.txt"), text)
    git(folder, "add", "notes.txt")
    git(folder, "commit", "--quiet", "--no-verify", "--message", "Write notes")
  end

  private def write_hook
    hooks = File.join(@folder, "hooks")
    FileUtils.mkdir_p(hooks)
    File.write(File.join(hooks, "pre-commit"), <<~SH)
      #!/bin/sh
      exec "#{Gem.ruby}" --disable-gems -e 'require ARGV[0]; StagedCheckout.new(Dir.pwd, ARGV[1]).write' "#{STAGED_CHECKOUT}" "#{@checkout}"
    SH
    File.chmod(0o755, File.join(hooks, "pre-commit"))
    git(@repository, "config", "core.hooksPath", hooks)
  end

  private def git(folder, *arguments)
    identity = %w[-c user.name=Test -c user.email=test@example.invalid -c commit.gpgSign=false]
    output, error, status = Open3.capture3(ENVIRONMENT, "git", "-C", folder, *identity, *arguments)

    assert_predicate status, :success?, "git #{arguments.join(' ')}: #{error}"
    output
  end
end
