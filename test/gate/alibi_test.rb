# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require_relative "../test_helper"

class AlibiTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_rake_alibi_passes_with_the_git_folder_that_git_gives_a_hook_in_a_linked_worktree
    git_folder, status = Open3.capture2("git", "-C", ROOT, "rev-parse", "--absolute-git-dir")

    assert_predicate status, :success?
    output, status = Open3.capture2e({ "GIT_DIR" => git_folder.chomp }, Gem.ruby, "-S", "rake", "alibi", chdir: ROOT)

    assert_predicate status, :success?, output
  end
end
