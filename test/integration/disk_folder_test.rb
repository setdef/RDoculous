# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class DiskFolderTest < Minitest::Test
  def setup
    @path = Dir.mktmpdir("rdoculous-disk-folder-test-")
    Dir.mkdir(File.join(@path, "docs"))
    File.write(File.join(@path, "docs", "café_md.html"), "")
    @folder = RDoculous::DiskFolder.new(@path)
  end

  def teardown = FileUtils.rm_rf(@path)

  def test_gives_the_names_in_a_folder_of_its = assert_equal [["docs"], ["café_md.html"]], [@folder.names("."), @folder.names("docs")]

  def test_gives_no_names_for_a_folder_that_it_lacks = assert_empty @folder.names("gone")

  def test_tells_a_folder_from_a_file = assert_equal [true, false], [@folder.folder?("docs"), @folder.folder?("docs/café_md.html")]

  def test_tells_one_entry_from_two = assert_equal [true, false], [@folder.one?("docs", "./docs"), @folder.one?("docs", "docs/café_md.html")]
end
