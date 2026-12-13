# frozen_string_literal: true

require_relative "test_helper"

class SidebarSectionsTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
  end

  VERSION = Version.new("v1.2.1", "v1.2", {
    "README.md" => "# Shop\n",
    "CONTRIBUTING.md" => "# Contributing\n",
    "docs/contributors/roles.md" => "# Roles\n",
    "docs/how-to/release.md" => "# Release\n",
    "docs/reference/cli.md" => "# The command line\n",
    "examples/cart/README.md" => "# The cart\n",
  })

  SECTIONS = RDoculous::Sections.new(all: [
    RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "docs/contributors/**")),
    RDoculous::Section.new(title: "Ready Reference", pattern: RDoculous::PathPattern.new(text: "docs/{how-to,reference}/**"), calls: RDoculous::Calls.of(RDoculous::Setting.by_name(Ferro::Kdl::KdlDocument.parse(%(call "docs/reference" "Detailed Info"\ncall (regex)#"^The "# ""\n))).fetch("call"))),
  ])

  # Each test builds the docs, so a change to the code that renders them
  # changes what each test reads.
  def setup
    @site = Dir.mktmpdir("rdoculous-sidebar-sections-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    look = RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: [], sidebar: RDoculous::Sidebar.new(hidden: [], unsearched: [], sections: SECTIONS))
    RDoculous::Reference.new(look:, version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_shows_each_section_in_order_then_the_pages_no_section_holds = assert_equal ["Contributors", "Ready Reference", "Pages", "Examples"], titles("docs/how-to/release_md.html")

  def test_lists_a_section_s_pages_without_the_folders_that_hold_them_all = assert_match %r{>Contributors</span>(?:(?!</summary>).)*</summary><ul class="nav-list"><li><a href="\./docs/contributors/roles_md\.html">Roles</a></li></ul>}, sidebar("index.html")

  def test_links_a_folder_in_a_section_to_its_index = assert_includes sidebar("docs/how-to/release_md.html"), '<a href="../../docs/how-to/index.html">How-to</a>'

  def test_gives_a_folder_in_a_section_the_anchor_text_a_call_gives = assert_includes sidebar("index.html"), '<a href="./docs/reference/index.html">Detailed Info</a>'

  def test_rewrites_a_page_s_anchor_text_in_a_section_as_a_call_gives = assert_includes sidebar("index.html"), '<a href="./docs/reference/cli_md.html">command line</a>'

  def test_keeps_the_viewer_s_pages_in_one_section = assert_equal ["Pages", "Docs"], titles("examples/cart/README_md.html")

  private def titles(path) = sidebar(path).scan(%r{<span class="nav-section-title">([^<]+)</span>}).flatten

  private def sidebar(path) = File.read(File.join(@site, "v1.2", path))[%r{<nav id="sidebar-navigation".*?</nav>}m].gsub(/>\s+</, "><")
end
