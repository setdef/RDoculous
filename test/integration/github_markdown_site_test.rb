# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../test_helper"

class GitHubMarkdownSiteTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.merge(IMAGES).slice(*paths)
    def hosting = RDoculous::NoHosting::NONE
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def documented = files
    def publishable = RDoculous::PublishableFiles.new(listed: files.keys, sources: RDoculous::Sources::DEFAULT)
    def supplies = RDoculous::Supplies::NONE
    def summary = nil
    def released? = true
  end

  FILES = {
    "README.md" => "# Shop\n\nSee [the guide](doc/guide.md).\n",
    "doc/guide.md" => "# The `guide`\n\nRead this first.\n\n> [!TIP]\n> Start with [the tour](tour.md#start).\n\n![A chart](images/chart.png)\n\n```ruby\ndef shop = 1\n```\n",
    "doc/tour.md" => "<div id=\"search-field\"></div>\n\n# Tour\n\n## Start\n\n## Table of contents\n\n[up](#table-of-contents)\n",
    "doc/menu.md" => "# Menu\n\nCaf\xE9 au lait.\n".b,
    "doc/prices.md" => "# Prices\n\n#{'A price. ' * 120}\n\nCaf\xE9 au lait.\n".b,
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
  }.freeze

  IMAGES = { "doc/images/chart.png" => "PNG" }.freeze

  VERSION = Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), FILES)

  def setup
    @site = Dir.mktmpdir("rdoculous-github-markdown-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:), version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_renders_a_guide_as_github_does = assert_includes read("doc/guide_md.html"), %(<div class="markdown-alert markdown-alert-tip">)

  def test_colors_a_ruby_block_of_a_guide = assert_includes read("doc/guide_md.html"), %(<pre lang="ruby"><code><span class="ruby-keyword">def</span> <span class="ruby-identifier">shop</span>)

  def test_links_a_guide_to_another_s_heading = assert_includes read("doc/guide_md.html"), 'href="tour_md.html#user-content-start"'

  def test_gives_each_id_of_a_page_to_one_element = assert_equal 1, read("doc/tour_md.html").scan('id="table-of-contents"').size

  def test_gives_a_tag_s_id_that_shares_aliki_s_the_prefix = assert_equal 1, read("doc/tour_md.html").scan('id="search-field"').size

  def test_leads_a_link_to_a_heading_that_shares_aliki_s_id_to_the_heading = assert_includes read("doc/tour_md.html"), 'href="#user-content-table-of-contents">up</a>'

  def test_renders_the_main_page_as_github_does = assert_includes read("index.html"), 'href="doc/guide_md.html"'

  def test_renders_a_guide_that_isn_t_utf_8_with_replacement_characters = assert_includes read("doc/menu_md.html"), "Caf� au lait."

  def test_renders_a_guide_whose_first_byte_that_isn_t_utf_8_comes_after_its_first_kilobyte = assert_includes read("doc/prices_md.html"), "Caf� au lait."

  def test_copies_the_image_a_guide_shows = assert_equal "PNG", read("doc/images/chart.png")

  def test_titles_a_guide_in_the_sidebar_with_its_first_heading = assert_includes read("doc/tour_md.html"), ">The guide</a>"

  private def read(path) = File.read(File.join(@site, "trunk", path))
end
