# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/parts"

class WorktreeTest < Minitest::Test
  def test_has_every_file_of_the_version_while_the_block_runs_in_it
    files = Array.new(1001) { "docs/#{it}.md" }.to_h { [it, "# #{it}\n"] }.merge(".rdoc_options" => "", "lib/caf\u00e9.rb" => "puts 1\n")
    folder = nil

    assert_equal files, (within(files) { folder = Dir.pwd and files.keys.to_h { |path| [path, File.read(path, encoding: "UTF-8")] } })
    refute_path_exists folder
  end

  def test_goes_back_to_the_current_folder = assert_equal(Dir.pwd, within({}) { nil }.then { Dir.pwd })

  # RDoc works out a file's path from the root, with the paths that the disk has.
  def test_has_the_real_path_of_its_folder = within({}) { assert_equal File.realpath("."), Dir.pwd }

  # No file system has a name of 300 characters, and git has.
  def test_lacks_a_file_whose_name_the_disk_can_t_have = assert_equal(["README.md"], within({ "#{'a' * 300}.md" => "", "README.md" => "" }) { Dir.children(".") })

  def test_refuses_a_file_outside_the_folder
    error = assert_raises(RDoculous::Error) { within({ "../secret.txt" => "" }) { nil } }

    assert_equal "../secret.txt names a file outside the version's folder", error.message
  end

  private def within(files, &) = RDoculous::Worktree.of(Parts.version(files), &)
end
