# frozen_string_literal: true

require "json"
require_relative "test_helper"

class GitHubMarkdownSiteTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def read(paths) = files.slice(*paths)
  end

  # A sanitizer that cleans nothing, so a test reads the converter's HTML.
  class Unchanged
    def clean(html) = html
  end

  FILES = {
    "README.md" => "# Shop\n\nSee [the guide](doc/guide.md).\n",
    "doc/guide.md" => "# The `guide`\n\nRead this first.\n\n> [!TIP]\n> Start with [the tour](tour.md#start).\n\n![A chart](images/chart.png)\n",
    "doc/tour.md" => "# Tour\n\n## Start\n",
    "doc/images/chart.png" => "PNG",
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
  }.freeze

  VERSION = Version.new("trunk", "trunk", FILES)

  def setup
    @site = Dir.mktmpdir("rdoculous-github-markdown-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    markdown = RDoculous::GitHubMarkdown.new(sanitizer: Unchanged.new)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: []), version: VERSION, github_markdown: markdown).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_renders_a_guide_as_github_does = assert_includes read("doc/guide_md.html"), %(<div class="markdown-alert markdown-alert-tip">)

  def test_links_a_guide_to_another_s_heading = assert_includes read("doc/guide_md.html"), 'href="tour_md.html#start"'

  def test_renders_the_main_page_as_github_does = assert_includes read("index.html"), 'href="doc/guide_md.html"'

  def test_copies_the_image_a_guide_shows = assert_equal "PNG", read("doc/images/chart.png")

  def test_titles_a_guide_in_the_sidebar_with_its_first_heading = assert_includes read("doc/tour_md.html"), ">The guide</a>"

  def test_finds_a_guide_in_the_search_by_its_first_heading_and_paragraph = assert_equal(
    { "name" => "The guide", "snippet" => "Read this first." },
    search.find { it["path"] == "doc/guide_md.html" }.slice("name", "snippet")
  )

  private def read(path) = File.read(File.join(@site, "trunk", path))

  private def search = JSON.parse(read("js/search_data.js").delete_prefix("var search_data = ").delete_suffix(";")).fetch("index")
end
