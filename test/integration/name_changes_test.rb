# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require_relative "../test_helper"
require_relative "../support/refusal"
require_relative "../support/written_folder"

# The disk is a stand-in, so that each test holds on a disk that ignores case
# and on one that tells it apart.
class NameChangesTest < Minitest::Test
  # Another program that keeps what it has, however long a build pauses.
  Keeper = Data.define(:pauses) do
    def sleep(seconds) = pauses << seconds
  end

  def setup
    @folder = Dir.mktmpdir("rdoculous-name-changes-test-")
    %w[API GUI trunk/Docs].each { FileUtils.mkdir_p(File.join(@folder, it)) }
    ["trunk/Docs/Price List.pdf", "trunk/Docs/Usage_md.html", "trunk/index.html"].each { File.write(File.join(@folder, it), "") }
    @keeper = Keeper.new([])
    @refusals = []
  end

  def teardown
    @refusals.each(&:let_go)
    FileUtils.rm_rf(@folder)
  end

  def test_renames_what_the_disk_has_under_another_name
    assert_empty make(%w[trunk trunk/docs trunk/docs/usage_md.html trunk/index.html])
    assert_equal %w[docs index.html], names("trunk")
    assert_equal ["Price List.pdf", "usage_md.html"], names("trunk/docs")
  end

  def test_passes_over_a_path_that_leads_nowhere
    assert_empty make(%w[trunk/start.html gone/start.html])
    assert_equal %w[Docs index.html], names("trunk")
  end

  def test_leaves_the_names_on_a_disk_that_tells_case_apart
    assert_empty make(%w[trunk/docs trunk/docs/usage_md.html], ignores_case: false)
    assert_equal %w[Docs index.html], names("trunk")
  end

  def test_doesn_t_wait_when_the_system_lets_it_make_every_change
    make(%w[trunk/docs])

    assert_empty @keeper.pauses
  end

  def test_waits_until_the_system_lets_it_make_a_change
    refuse("docs")

    assert_empty make(%w[trunk/docs], clock: @refusals.first)
    assert_equal %w[docs index.html], names("trunk")
  end

  def test_waits_once_for_all_the_changes_and_gives_those_that_are_left
    refuse("Api", "Gui")

    assert_equal [change("API", "Api"), change("GUI", "Gui")], make(%w[Api Gui trunk/docs])
    assert_equal [1, 2, 3], @keeper.pauses
    assert_equal [%w[API GUI trunk], %w[docs index.html]], [names("."), names("trunk")]
  end

  def test_finds_every_file_and_folder_of_a_site_the_hidden_ones_too
    File.write(File.join(@folder, "trunk/.github_md.html"), "")

    assert_equal ["trunk", "trunk/.github_md.html", "trunk/Docs", "trunk/Docs/Price List.pdf", "trunk/Docs/Usage_md.html", "trunk/index.html"], RDoculous::NameChanges.of(@folder, @folder).paths.sort - %w[. API GUI]
  end

  private def make(paths, ignores_case: true, clock: @keeper)
    disk = WrittenFolder.new(["API/Cart.html", "GUI/Cart.html", "trunk/Docs/Price List.pdf", "trunk/Docs/Usage_md.html", "trunk/index.html"], ignores_case:)
    RDoculous::NameChanges.new(folder: @folder, on_disk: RDoculous::NamesOnDisk.new(disk), paths:).make(RDoculous::Patience.new(pauses: [1, 2, 3], clock:))
  end

  private def refuse(*names) = @refusals.concat(names.map { Refusal.of(it) })

  private def change(old, new) = RDoculous::NameChange.new(folder: @folder, old:, new:)

  private def names(folder) = Dir.children(File.join(@folder, folder)).sort
end
