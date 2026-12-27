# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/written_folder"

class MergedNamesTest < Minitest::Test
  def test_finds_nothing_on_a_disk_that_tells_case_apart = assert_empty among(%w[Docs/Cart.html docs/guide_md.html], ignores_case: false)

  def test_finds_two_folders_that_are_one_on_the_disk = assert_equal [folders("Docs", "docs")], among(%w[Docs/Cart.html docs/guide_md.html docs/start_md.html])

  def test_finds_them_whichever_was_written_first = assert_equal [folders("Docs", "docs")], among(%w[docs/guide_md.html Docs/Cart.html])

  def test_finds_two_files_that_are_one_on_the_disk = assert_equal [RDoculous::FileMerge.new(names: %w[Shop/API.html Shop/Api.html])], among(%w[Shop/Api.html Shop/API.html])

  def test_finds_the_folders_inside_folders_too = assert_equal [folders("Docs", "docs"), folders("docs/API", "docs/api")], among(%w[Docs/API/Cart.html docs/api/guide_md.html])

  def test_passes_over_a_path_that_was_never_written
    names = RDoculous::MergedNames.new(WrittenFolder.new(["index.html"], ignores_case: true))

    assert_empty names.among(["gone/page.html", "index.html", "gone.html"])
  end

  private def among(paths, ignores_case: true) = RDoculous::MergedNames.new(WrittenFolder.new(paths, ignores_case:)).among(paths)

  private def folders(*names) = RDoculous::FolderMerge.new(names:)
end
