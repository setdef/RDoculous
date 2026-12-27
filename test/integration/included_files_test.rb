# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class IncludedFilesTest < Minitest::Test
  Part = Data.define(:version, :reads) do
    def read(paths) = version.slice(*paths).tap { reads << paths }
  end

  def setup
    @reads = []
    @parent = Dir.mktmpdir("rdoculous-included-files-test-")
    @root = File.join(@parent, "version")
    write(File.join(@root, "doc", "shared.txt"), "Shared in doc.\n")
    write(File.join(@root, "notes.txt"), "Notes at the root.\n")
    write(File.join(@parent, "secret.txt"), "A secret.\n")
  end

  def teardown = FileUtils.rm_rf(@parent)

  def test_includes_a_file_beside_the_page = assert_equal "Shared in doc.\n", included("shared.txt")

  def test_includes_a_file_in_a_folder_above_the_page = assert_equal "Notes at the root.\n", included("../notes.txt")

  def test_includes_a_file_from_the_root_of_the_version = assert_equal "Notes at the root.\n", included("notes.txt")

  def test_includes_a_file_of_the_version_that_the_run_s_folder_lacks
    version = { "doc/more.txt" => "Beside the page.\n", "lib/more.txt" => "In another folder.\n", "LICENSE" => "At the root.\n" }

    assert_equal version.values, %w[more.txt ../lib/more.txt LICENSE].map { included(it, version:) }
  end

  def test_includes_the_file_beside_the_page_before_the_one_at_the_root_that_the_run_s_folder_has = assert_equal "Notes in doc.\n", included("notes.txt", version: { "doc/notes.txt" => "Notes in doc.\n", "notes.txt" => "Notes at the root.\n" })

  def test_reads_no_file_of_the_version_that_the_run_s_folder_has
    version = { "doc/shared.txt" => "Read again.\n" }.freeze
    included("shared.txt", version:)

    assert_equal [%w[shared.txt]], @reads
  end

  def test_refuses_a_file_outside_the_version
    error = assert_raises(RDoculous::Error) { included("../../secret.txt") }

    assert_equal "doc/guide.rdoc includes ../../secret.txt, which is outside the version's files", error.message
  end

  # RDoc puts its root after the folders that --include gives.
  def test_refuses_a_file_from_a_folder_that_include_adds
    error = assert_raises(RDoculous::Error) { included("secret.txt", [@parent, @root]) }

    assert_equal "doc/guide.rdoc includes secret.txt, which is outside the version's files", error.message
  end

  def test_warns_of_a_file_that_isn_t_there_with_the_page_s_path_in_the_version
    warning = assert_raises(Minitest::UnexpectedWarning) { included("../../missing.txt") }

    assert_equal "Couldn't find file to include '../../missing.txt' from doc/guide.rdoc\n", warning.message
  end

  def test_gives_the_page_s_path_in_the_version_wherever_the_warning_has_the_page_s_path
    warning = assert_raises(Minitest::UnexpectedWarning) { included("#{page}.missing") }

    assert_equal "Couldn't find file to include 'doc/guide.rdoc.missing' from doc/guide.rdoc\n", warning.message
  end

  private def included(name, folders = [@root], version: {}) = RDoc::Markup::PreProcess.new(page, RDoculous::IncludePath.new(folders, root: RDoculous::StageFolder.new(@root, Part.new(version, @reads)))).include_file(name, "", Encoding::UTF_8)

  private def page = File.join(@root, "doc", "guide.rdoc")

  private def write(file, text)
    FileUtils.mkdir_p(File.dirname(file))
    File.binwrite(file, text)
  end
end
