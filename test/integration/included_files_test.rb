# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class IncludedFilesTest < Minitest::Test
  def setup
    @parent = Dir.mktmpdir("rdoculous-included-files-test-")
    @root = File.join(@parent, "version")
    write("version/doc/shared.txt", "Shared in doc.\n")
    write("version/doc/hours.txt", "Hours in doc.\n")
    write("version/hours.txt", "Hours at the root.\n")
    write("version/notes.txt", "Notes at the root.\n")
    write("secret.txt", "A secret.\n")
  end

  def teardown = FileUtils.rm_rf(@parent)

  def test_includes_a_file_beside_the_page = assert_equal "Shared in doc.\n", included("shared.txt")

  def test_includes_a_file_in_a_folder_above_the_page = assert_equal "Notes at the root.\n", included("../notes.txt")

  def test_includes_a_file_from_the_root_of_the_version = assert_equal "Notes at the root.\n", included("notes.txt")

  def test_includes_the_file_beside_the_page_before_the_one_at_the_root = assert_equal "Hours in doc.\n", included("hours.txt")

  def test_refuses_a_file_outside_the_version
    error = assert_raises(RDoculous::Error) { included("../../secret.txt") }

    assert_equal "doc/guide.rdoc includes ../../secret.txt, which is outside the version's files", error.message
  end

  # RDoc puts its root after the folders that --include gives.
  def test_refuses_a_file_from_a_folder_that_include_adds
    error = assert_raises(RDoculous::Error) { included("secret.txt", [@parent, "."]) }

    assert_equal "doc/guide.rdoc includes secret.txt, which is outside the version's files", error.message
  end

  def test_warns_of_a_file_that_isn_t_there_with_the_page_s_path_in_the_version
    warning = assert_raises(Minitest::UnexpectedWarning) { included("../../missing.txt") }

    assert_equal "Couldn't find file to include '../../missing.txt' from doc/guide.rdoc\n", warning.message
  end

  # RDoc reads a version in its folder, by the paths from there.
  private def included(name, folders = ["."]) = Dir.chdir(@root) { RDoc::Markup::PreProcess.new("doc/guide.rdoc", folders).include_file(name, "", Encoding::UTF_8) }

  private def write(path, text)
    file = File.join(@parent, path)
    FileUtils.mkdir_p(File.dirname(file))
    File.binwrite(file, text)
  end
end
