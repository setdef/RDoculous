# frozen_string_literal: true

require "json"
require_relative "test_helper"

class StandaloneSectionsTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
  end

  VERSION = Version.new("v1.2.1", "v1.2", {
    "README.md" => "# Shop\n",
    "CONTRIBUTING.md" => "# Contributing\n",
    "doc/intro.md" => "# Intro\n",
    "docs/README.md" => "# The guides\n",
    "docs/how-to/release.md" => "# Release\n",
    "docs/reference/cli.md" => "# The command line\n",
  })

  SECTIONS = RDoculous::Sections.new(all: [
    RDoculous::Section.new(title: "Guides", pattern: RDoculous::PathPattern.new(text: "docs/**")).standing_alone,
  ])

  # Each test builds the docs, so a change to the code that renders them
  # changes what each test reads.
  def setup
    @site = Dir.mktmpdir("rdoculous-standalone-sections-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    hidden = [RDoculous::PathPattern.new(text: "docs/reference/**")]
    look = RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: [], sidebar: RDoculous::Sidebar.new(hidden:, unsearched: [], sections: SECTIONS))
    RDoculous::Reference.new(look:, version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_builds_the_section_as_a_site_in_the_folder_its_pattern_names = %w[docs/index.html docs/how-to/release_md.html docs/js/search_data.js].each { assert_path_exists File.join(@site, "v1.2", it) }

  def test_titles_the_section_s_pages_with_the_section_after_the_version_s_label = assert_includes read("docs/how-to/release_md.html"), "Shop v1.2.1 Guides</title>"

  def test_lists_the_section_in_the_docs_sidebar_in_its_place = assert_equal ["Guides", "Pages"], titles("index.html")

  def test_leads_the_docs_sidebar_s_links_into_the_section_s_site = assert_includes sidebar("index.html"), '<a href="./docs/how-to/release_md.html">Release</a>'

  def test_names_a_page_of_the_section_by_its_first_heading = assert_includes sidebar("index.html"), ">The guides</a>"

  def test_leads_the_section_s_site_back_to_the_docs = assert_equal ["Pages", "Docs"], titles("docs/how-to/release_md.html")

  def test_lists_the_section_s_pages_in_its_own_sidebar = assert_includes sidebar("docs/how-to/release_md.html"), ">Release</a>"

  def test_leaves_the_docs_own_pages_out_of_the_section_s_sidebar = refute_includes sidebar("docs/how-to/release_md.html"), ">Contributing<"

  def test_leaves_the_section_s_pages_out_of_the_docs_search = assert_equal ["Intro"], search.map { it["name"] }

  def test_leaves_a_page_the_sidebar_hides_out_of_the_docs_sidebar_and_builds_it_all_the_same = assert_equal [false, true], [sidebar("index.html").include?(">The command line</a>"), File.exist?(File.join(@site, "v1.2", "docs/reference/cli_md.html"))]

  def test_leaves_the_docs_pages_out_of_the_section_s_search = assert_equal ["The command line", "The guides", "Release"].sort, search("docs/").map { it["name"] }.sort

  private def search(folder = "") = JSON.parse(read("#{folder}js/search_data.js").delete_prefix("var search_data = ").delete_suffix(";")).fetch("index")

  private def titles(path) = sidebar(path).scan(%r{<span class="nav-section-title">([^<]+)</span>}).flatten

  private def sidebar(path) = read(path)[%r{<nav id="sidebar-navigation".*?</nav>}m].gsub(/>\s+</, "><")

  private def read(path) = File.read(File.join(@site, "v1.2", path))
end
