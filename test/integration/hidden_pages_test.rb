# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class HiddenPagesTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
    def hosting = RDoculous::NoHosting::NONE
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def documented = files
    def publishable = RDoculous::PublishableFiles.new(listed: files.keys, sources: RDoculous::Sources::DEFAULT)
    def supplies = RDoculous::Supplies::NONE
    def summary = nil
    def released? = true
  end

  VERSION = Version.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]), {
    "README.md" => "# Shop\n\nSee [the archived notes](docs/archived/notes.md).\n",
    "AGENTS.md" => "# Agents\n",
    "docs/guide.md" => "# Guide\n",
    "docs/archived/notes.md" => "# Archived notes\n",
    "examples/cart/README.md" => "# The cart\n",
    "examples/cart/app.rb" => "# Prints the cart.\nputs 1\n",
    "examples/verify_cart/README.md" => "# Verify the cart\n",
  })

  HIDDEN = %w[AGENTS.md docs/archived examples/verify_*].map { RDoculous::PathPattern.new(text: it) }

  EXAMPLES = RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Pages", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))])

  # Each test builds its own docs. With a shared build, Poka-Yoke Mutation would
  # check the code that renders them with the first test alone.
  def setup
    @site = Dir.mktmpdir("rdoculous-hidden-pages-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    look = RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, sidebar: RDoculous::Sidebar.new(hidden: HIDDEN, sections: EXAMPLES))
    RDoculous::Reference.new(look:, version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_lists_a_page_no_pattern_covers_in_the_sidebar = assert_includes sidebar("index.html"), ">Guide</a>"

  def test_leaves_a_page_a_pattern_covers_out_of_the_sidebar = %w[>Agents< >Archived notes<].each { refute_includes sidebar("index.html"), it }

  def test_still_builds_a_page_a_pattern_covers = assert_equal [true, true], %w[AGENTS_md.html docs/archived/notes_md.html].map { File.exist?(File.join(@site, "v1.2", it)) }

  def test_still_links_to_a_page_a_pattern_covers = assert_includes read("index.html"), 'href="docs/archived/notes_md.html"'

  def test_still_builds_the_index_of_a_folder_a_pattern_covers = assert_includes read("docs/archived/index.html"), ">Archived notes</a>"

  def test_leaves_an_example_a_pattern_covers_out_of_the_sidebar_of_an_example_s_page = refute_includes sidebar("examples/cart/app_rb.html"), "Verify the cart"

  def test_still_builds_the_page_of_an_example_a_pattern_covers = assert_path_exists File.join(@site, "v1.2", "examples/verify_cart/README_md.html")

  private def read(path) = File.read(File.join(@site, "v1.2", path))

  private def sidebar(path) = read(path)[%r{<nav id="sidebar-navigation".*?</nav>}m]
end
