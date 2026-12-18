# frozen_string_literal: true

require "open3"
require_relative "../test_helper"

# The commit hook runs `rake alibi` with the variables that git sets for a
# hook. In a linked worktree, git sets GIT_DIR to the worktree's git folder
# and leaves GIT_WORK_TREE unset, and the check still has to pass wherever it
# passes when run directly.
class AlibiTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_rake_alibi_passes_with_the_git_folder_that_git_gives_a_hook_in_a_linked_worktree
    git_folder, status = Open3.capture2("git", "-C", ROOT, "rev-parse", "--absolute-git-dir")

    assert_predicate status, :success?
    output, status = Open3.capture2e({ "GIT_DIR" => git_folder.chomp }, Gem.ruby, "-S", "rake", "alibi", chdir: ROOT)

    assert_predicate status, :success?, output
  end
end
