# frozen_string_literal: true

require_relative "test_helper"
require "json"

class HiddenPagesTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
  end

  VERSION = Version.new("v1.2.1", "v1.2", {
    "README.md" => "# Shop\n\nSee [the archived notes](docs/archived/notes.md).\n",
    "AGENTS.md" => "# Agents\n",
    "docs/guide.md" => "# Guide\n",
    "docs/archived/notes.md" => "# Archived notes\n",
    "docs/faq.md" => "# Questions\n",
    "examples/cart/README.md" => "# The cart\n",
    "examples/cart/app.rb" => "# Prints the cart.\nputs 1\n",
    "examples/verify_cart/README.md" => "# Verify the cart\n",
  })

  UNSEARCHED = %w[AGENTS.md docs/archived examples/verify_*].map { RDoculous::PathPattern.new(text: it) }

  HIDDEN = [*UNSEARCHED, RDoculous::PathPattern.new(text: "docs/faq.md")]

  # Each test builds the docs, so a change to the code that renders them
  # changes what each test reads.
  def setup
    @site = Dir.mktmpdir("rdoculous-hidden-pages-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    look = RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: [], sidebar: RDoculous::Sidebar.new(hidden: HIDDEN, unsearched: UNSEARCHED))
    RDoculous::Reference.new(look:, version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_lists_a_page_no_pattern_covers_in_the_sidebar = assert_includes sidebar("index.html"), ">Guide</a>"

  def test_leaves_a_page_a_pattern_covers_out_of_the_sidebar = %w[>Agents< >Archived notes<].each { refute_includes sidebar("index.html"), it }

  def test_still_builds_a_page_a_pattern_covers = assert_equal [true, true], %w[AGENTS_md.html docs/archived/notes_md.html].map { File.exist?(File.join(@site, "v1.2", it)) }

  def test_still_links_to_a_page_a_pattern_covers = assert_includes read("index.html"), 'href="docs/archived/notes_md.html"'

  def test_still_builds_the_index_of_a_folder_a_pattern_covers = assert_includes read("docs/archived/index.html"), ">Archived notes</a>"

  def test_leaves_an_example_whose_readme_a_pattern_covers_out_of_the_examples_section = assert_equal ["The cart"], sidebar("index.html").scan(%r{examples/[^"]+">([^<]+)</a>}).flatten

  def test_leaves_a_page_a_pattern_covers_out_of_the_viewer_s_sidebar = refute_includes sidebar("examples/cart/app_rb.html"), "Verify the cart"

  def test_still_builds_the_viewer_s_page_of_an_example_a_pattern_covers = assert_path_exists File.join(@site, "v1.2", "examples/verify_cart/README_md.html")

  def test_finds_a_page_no_pattern_covers_in_the_search = assert_includes search.map { it["name"] }, "Guide"

  def test_leaves_a_page_a_pattern_covers_out_of_the_search = refute_includes search.map { it["name"] }, "Archived notes"

  def test_keeps_a_page_a_searchable_pattern_covers_in_the_search = assert_includes search.map { it["name"] }, "Questions"

  def test_leaves_a_searchable_pattern_s_page_out_of_the_sidebar = refute_includes sidebar("index.html"), ">Questions<"

  def test_leaves_an_example_a_pattern_covers_out_of_the_viewer_s_search = assert_equal %w[examples/cart/README.md examples/cart/app.rb], search("examples/").map { it["name"] }.sort

  private def search(folder = "") = JSON.parse(read("#{folder}js/search_data.js").delete_prefix("var search_data = ").delete_suffix(";")).fetch("index")

  private def read(path) = File.read(File.join(@site, "v1.2", path))

  private def sidebar(path) = read(path)[%r{<nav id="sidebar-navigation".*?</nav>}m]
end
