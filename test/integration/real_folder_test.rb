# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

# On GitHub's Windows runners, TMP is a path with a short 8.3 name, and Dir.glob
# gives the long names of the folders in a path.
class RealFolderTest < Minitest::Test
  def setup = @root = Dir.mktmpdir("rdoculous-real-folder-")

  def teardown = FileUtils.rm_rf(@root)

  def test_holds_the_files_that_a_glob_of_its_path_lists
    FileUtils.touch(File.join(@root, "README.md"))
    folder = RDoculous::RealFolder.of(@root)

    assert_equal %w[README.md], Dir.glob(File.join(folder.path, "*")).select { folder.holds?(it) }.map { folder.relative(it) }
  end
end
