# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class StageTest < Minitest::Test
  def test_gives_rdoc_the_root_the_readme_and_each_file = Dir.mktmpdir do |folder|
    arguments = RDoculous::Stage.new(folder:, files: { "lib/shop.rb" => "", "README.md" => "" }).arguments

    assert_equal ["--root", folder, "--main", "README.md", File.join(folder, "lib/shop.rb"), File.join(folder, "README.md")], arguments
  end

  def test_gives_rdoc_the_named_file_as_the_main_page = Dir.mktmpdir do |folder|
    arguments = RDoculous::Stage.new(folder:, files: { "profile/README.md" => "", "README.md" => "" }, main_page: RDoculous::MainPage.new(names: ["profile/README.md"])).arguments

    assert_equal ["--root", folder, "--main", "profile/README.md"], arguments.first(4)
  end

  def test_gives_rdoc_the_readme_as_the_main_page_when_the_files_lack_the_named_file = Dir.mktmpdir do |folder|
    assert_equal ["--root", folder, "--main", "README.md"], RDoculous::Stage.new(folder:, files: { "README.md" => "" }, main_page: RDoculous::MainPage.new(names: ["profile/README.md"])).arguments.first(4)
  end

  def test_gives_rdoc_no_main_page_without_a_readme = Dir.mktmpdir do |folder|
    assert_equal ["--root", folder, File.join(folder, "lib/shop.rb")], RDoculous::Stage.new(folder:, files: { "lib/shop.rb" => "" }).arguments
  end

  def test_writes_the_signatures_without_giving_them_to_rdoc = Dir.mktmpdir do |folder|
    supplies = RDoculous::Supplies::NONE.with(signatures: { "sig/shop.rbs" => "class Shop\nend\n", "sig/till.rbs" => "class Till\nend\n" })

    assert_equal ["--root", folder, File.join(folder, "sig/shop.rbs")], RDoculous::Stage.new(folder:, files: { "sig/shop.rbs" => "class Shop\nend\n" }, supplies:).arguments
    assert_equal "class Till\nend\n", File.read(File.join(folder, "sig/till.rbs"))
  end

  def test_writes_each_file_in_its_folder = Dir.mktmpdir do |folder|
    RDoculous::Stage.new(folder:, files: { "doc/guides/start.md" => "# Start\n" }).arguments

    assert_equal "# Start\n", File.read(File.join(folder, "doc/guides/start.md"))
  end

  def test_refuses_a_path_into_a_sibling_folder_whose_name_starts_with_its_own = Dir.mktmpdir do |parent|
    folder = File.join(parent, "stage")
    stage = RDoculous::Stage.new(folder:, files: { "../stage-x/evil.md" => "" })

    assert_raises(RDoculous::Error) { stage.arguments }
  end
end
