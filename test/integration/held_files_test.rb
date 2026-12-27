# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/counting_git"
require_relative "../support/repository"

class HeldFilesTest < Minitest::Test
  # Its address of a path is the path, except for one that it doesn't know.
  Host = Data.define do
    def file(path) = (path unless path.end_with?("unknown.md"))
  end

  def setup = @repository = Repository.new.write("LICENSE" => "MIT\n", "docs/unknown.md" => "", "docs/a [b] é.md" => "", "gems/cart/README.md" => "# Cart\n")

  def teardown = @repository.delete

  def test_has_the_address_of_a_file_and_of_a_folder_that_the_commit_has
    @repository.commit
    paths = ["../../LICENSE", "../../docs", "../../docs/a [b] é.md", "../cart", "../..", "README.md"]

    assert_equal(paths, paths.map { held.file(it) })
  end

  def test_has_the_address_of_a_symbolic_link
    File.symlink("LICENSE", File.join(@repository.root, "COPYING"))
    @repository.commit

    assert_equal "../../COPYING", held.file("../../COPYING")
  end

  def test_has_no_address_of_what_the_commit_lacks
    @repository.commit
    @repository.write("NEW.md" => "").git("add", "NEW.md")

    assert_equal [nil, nil, nil], %w[../../NEW.md ../../docs/gone.md ../../docs/*.md].map { held.file(it) }
  end

  def test_has_no_address_of_a_submodule
    commit = @repository.commit.git("rev-parse", "HEAD").chomp
    @repository.git("update-index", "--add", "--cacheinfo", "160000,#{commit},vendor/tea")
    @repository.git("commit", "--quiet", "--message", "Add a submodule")

    assert_nil held.file("../../vendor/tea")
  end

  def test_reads_the_commit_that_its_point_is_at
    @repository.commit(tag: "v1.0.0")
    FileUtils.rm(File.join(@repository.root, "LICENSE"))
    @repository.commit

    assert_equal [nil, "../../LICENSE"], [held, held(RDoculous::Release::Tag.new(name: "v1.0.0", number: "1.0.0"))].map { it.file("../../LICENSE") }
  end

  def test_asks_git_once_for_a_path_and_never_for_one_without_an_address
    @repository.commit
    held = self.held
    %w[../../LICENSE ../../docs/gone.md ../../docs/unknown.md].each { |path| 2.times { held.file(path) } }

    assert_equal 2, git.tree_listings
  end

  private def git = @git ||= CountingGit.new(File.join(@repository.root, "gems/cart"))

  private def held(point = RDoculous::Head.new(git)) = RDoculous::HeldFiles.new(git:, point:, hosting: Host.new)
end
