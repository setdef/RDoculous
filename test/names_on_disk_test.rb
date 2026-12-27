# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/written_folder"

class NamesOnDiskTest < Minitest::Test
  # A disk that counts the questions about each path.
  Counted = Data.define(:disk, :questions) do
    def names(path) = disk.names(ask(path))

    def entry(path) = disk.entry(ask(path))

    private def ask(path) = path.tap { questions[it] += 1 }
  end

  def test_gives_the_name_that_the_disk_has_for_another = assert_equal "docs/Usage_md.html", names.in_place_of("docs/usage_md.html")

  def test_gives_the_name_of_a_folder = assert_equal "docs", names.in_place_of("Docs")

  def test_gives_nothing_for_a_name_that_the_disk_has = assert_nil names.in_place_of("docs/Usage_md.html")

  def test_gives_nothing_for_a_name_that_leads_nowhere = assert_nil names.in_place_of("docs/start_md.html")

  def test_gives_nothing_on_a_disk_that_tells_case_apart = assert_nil names(ignores_case: false).in_place_of("docs/usage_md.html")

  # A folder of a site can have thousands of files.
  def test_asks_the_disk_once_for_what_the_folder_has
    disk = Counted.new(WrittenFolder.new(%w[docs/Usage_md.html docs/guide_md.html], ignores_case: true), Hash.new(0))
    names = RDoculous::NamesOnDisk.new(disk)
    %w[docs/usage_md.html docs/Guide_md.html docs/guide_md.html].each { names.in_place_of(it) }

    assert_equal({ "docs" => 1, "docs/usage_md.html" => 1, "docs/Guide_md.html" => 1, "docs/Usage_md.html" => 1, "docs/guide_md.html" => 1 }, disk.questions)
  end

  private def names(ignores_case: true) = RDoculous::NamesOnDisk.new(WrittenFolder.new(%w[docs/Usage_md.html docs/guide_md.html], ignores_case:))
end
