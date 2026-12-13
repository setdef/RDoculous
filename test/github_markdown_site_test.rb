# frozen_string_literal: true

require "json"
require_relative "test_helper"

class GitHubMarkdownSiteTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
  end

  FILES = {
    "README.md" => "# Shop\n\nSee [the guide](doc/guide.md).\n",
    "doc/guide.md" => "# The `guide`\n\nRead this first.\n\n> [!TIP]\n> Start with [the tour](tour.md#start).\n\n![A chart](images/chart.png)\n\n```ruby\ndef shop = 1\n```\n",
    "doc/tour.md" => "<div id=\"search-field\"></div>\n\n# Tour\n\n## Start\n\n## Table of contents\n\n[up](#table-of-contents)\n",
    "doc/images/chart.png" => "PNG",
    "doc/menu.md" => "# Menu\n\nCaf\xE9 au lait.\n".b,
    "doc/prices.md" => "# Prices\n\n#{'A price. ' * 120}\n\nCaf\xE9 au lait.\n".b,
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
  }.freeze

  VERSION = Version.new("trunk", "trunk", FILES)

  def setup
    @site = Dir.mktmpdir("rdoculous-github-markdown-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: []), version: VERSION).write(@site)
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

  def test_holds_no_document_once_the_version_is_built = assert_empty RDoculous::GitHubMarkdown::Choice::MARKDOWN.documents

  def test_copies_the_image_a_guide_shows = assert_equal "PNG", read("doc/images/chart.png")

  def test_titles_a_guide_in_the_sidebar_with_its_first_heading = assert_includes read("doc/tour_md.html"), ">The guide</a>"

  def test_finds_a_guide_in_the_search_by_its_first_heading_and_paragraph = assert_equal(
    { "name" => "The guide", "snippet" => "Read this first." },
    search.find { it["path"] == "doc/guide_md.html" }.slice("name", "snippet")
  )

  private def read(path) = File.read(File.join(@site, "trunk", path))

  private def search = JSON.parse(read("js/search_data.js").delete_prefix("var search_data = ").delete_suffix(";")).fetch("index")
end
