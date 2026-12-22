# frozen_string_literal: true

require_relative "../test_helper"

# RDoc lists a folder's files with Dir.glob, which on Windows names each folder
# of a path by its long name, so a folder whose path has a short 8.3 name, as
# TMP has on a GitHub runner, holds RDoc's files only when its path has the long
# names too.
class RealFolderTest < Minitest::Test
  def setup = @root = Dir.mktmpdir("rdoculous-real-folder-")

  def teardown = FileUtils.rm_rf(@root)

  def test_holds_the_files_that_a_glob_of_its_path_lists
    FileUtils.touch(File.join(@root, "README.md"))
    folder = RDoculous::RealFolder.of(@root)

    assert_equal %w[README.md], Dir.glob(File.join(folder.path, "*")).select { folder.holds?(it) }.map { folder.relative(it) }
  end
end
