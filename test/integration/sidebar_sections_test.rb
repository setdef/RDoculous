# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class SidebarSectionsTest < Minitest::Test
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
    "README.md" => "# Shop\n",
    "CONTRIBUTING.md" => "# Contributing\n",
    "docs/contributors/roles.md" => "# Roles\n",
    "docs/how-to/release.md" => "# Release\n",
    "docs/reference/cli.md" => "# The command line\n",
    "examples/cart/README.md" => "# The cart\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    "demos/README.md" => "# Demos\n",
    "demos/app_todo/README.md" => "# Todo\n",
    "samples/app_chat/README.md" => "# Talk to a friend\n",
    "samples/app_paint/README.md" => "# Paint a picture\n",
    "samples/hello/README.md" => "# Hello, world\n",
    "apps/all_events/README.md" => "# Every terminal event\n",
    "apps/all_events/app.rb" => "puts :event\n",
    "apps/all_events/model/msg.rb" => "Msg = Data.define(:event)\n",
  })

  SECTIONS = RDoculous::Sections.new(all: [
    RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "docs/contributors/**")),
    RDoculous::Section.new(title: "Ready Reference", pattern: RDoculous::PathPattern.new(text: "docs/{how-to,reference}/**"), naming: RDoculous::Naming::Pages.new(calls: RDoculous::Calls.of(RDoculous::Setting.by_name(Ferro::Kdl::KdlDocument.parse(%(call "docs/reference" "Detailed Info"\ncall (regex)#"^The "# ""\n))).fetch("call")))),
    RDoculous::SectionSetting.new(RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(%(section path="demos/**" {\n  group "Applications" path="app_*" {\n    call "app_todo" "To-do List"\n  }\n}\n)).nodes.fetch(0)), RDoculous::Calls::NONE).section,
    RDoculous::SectionSetting.new(RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(%(section "Samples" path="samples/**" mode="files" {\n  group "Apps" path="app_*"\n  call "app_chat" "Chat App"\n}\n)).nodes.fetch(0)), RDoculous::Calls::NONE).section,
    RDoculous::SectionSetting.new(RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(%(section "Apps" path="apps/**" mode="files" with-files="rb"\n)).nodes.fetch(0)), RDoculous::Calls::NONE).section,
  ])

  # Each test builds its own docs. With a shared build, Poka-Yoke Mutation would
  # check the code that renders them with the first test alone.
  def setup
    @site = Dir.mktmpdir("rdoculous-sidebar-sections-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    look = RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, sidebar: RDoculous::Sidebar.new(hidden: [], sections: SECTIONS))
    RDoculous::Reference.new(look:, version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_shows_each_section_in_order_then_the_pages_no_section_holds = assert_equal ["Contributors", "Ready Reference", "Demos", "Samples", "Apps", "Pages", "Classes and Modules"], titles("docs/how-to/release_md.html")

  def test_gives_the_pages_no_section_holds_the_id_that_aliki_gives_its_one_section_of_pages = %w[index.html Shop.html].each { assert_equal ["Pages"], sidebar(it).scan(%r{<div id="fileindex-section" class="nav-section"><details [^>]*><summary [^>]*><span class="nav-section-icon">.*?</span><span class="nav-section-title">([^<]+)}).flatten, it }

  def test_lists_a_section_s_pages_without_the_folders_that_hold_them_all = assert_match %r{>Contributors</span>(?:(?!</summary>).)*</summary><ul class="nav-list"><li><a href="\./docs/contributors/roles_md\.html">Roles</a></li></ul>}, sidebar("index.html")

  def test_opens_and_closes_a_folder_in_a_section_by_its_name_without_a_link = assert_includes sidebar("docs/how-to/release_md.html"), "<summary>How To</summary>"

  def test_gives_a_folder_in_a_section_the_anchor_text_a_call_gives = assert_includes sidebar("index.html"), "<summary>Detailed Info</summary>"

  def test_rewrites_a_page_s_anchor_text_in_a_section_as_a_call_gives = assert_includes sidebar("index.html"), '<a href="./docs/reference/cli_md.html">command line</a>'

  def test_lists_a_section_s_groups_before_its_other_pages = assert_match %r{>Demos</span>(?:(?!</summary>).)*</summary><ul class="nav-list"><li><details><summary>Applications</summary><ul class="link-list"><li><details><summary>To-do List</summary><ul class="link-list"><li><a href="\./demos/app_todo/README_md\.html">Todo</a></li></ul></details></li></ul></details></li><li><a href="\./demos/README_md\.html">Demos</a></li></ul>}, sidebar("index.html")

  def test_lists_a_section_in_files_mode_as_a_tree_of_its_folders_and_pages_by_their_names = assert_match %r{>Samples</span>(?:(?!</summary>).)*</summary><ul class="nav-list"><li><details><summary>Apps</summary><ul class="link-list"><li><details><summary>Chat App</summary><ul class="link-list"><li><a href="\./samples/app_chat/README_md\.html">README\.md</a></li></ul></details></li><li><details><summary>app_paint</summary><ul class="link-list"><li><a href="\./samples/app_paint/README_md\.html">README\.md</a></li></ul></details></li></ul></details></li><li><details><summary>hello</summary><ul class="link-list"><li><a href="\./samples/hello/README_md\.html">README\.md</a></li></ul></details></li></ul>}, sidebar("index.html")

  def test_lists_a_section_s_source_files_in_files_mode_by_their_names_beside_its_pages = assert_match %r{>Apps</span>(?:(?!</summary>).)*</summary><ul class="nav-list"><li><details><summary>all_events</summary><ul class="link-list"><li><a href="\./apps/all_events/README_md\.html">README\.md</a></li><li><a href="\./apps/all_events/app_rb\.html">app\.rb</a></li><li><details><summary>model</summary><ul class="link-list"><li><a href="\./apps/all_events/model/msg_rb\.html">msg\.rb</a></li></ul></details></li></ul></details></li></ul>}, sidebar("index.html")

  def test_gives_an_example_s_page_the_sections_every_page_has = assert_equal titles("index.html"), titles("examples/cart/README_md.html")

  def test_opens_only_the_files_mode_section_that_holds_the_page = assert_equal ["Samples"], opened("samples/app_chat/README_md.html")

  def test_opens_only_the_files_mode_section_that_holds_a_source_file_s_page = assert_equal ["Apps"], opened("apps/all_events/model/msg_rb.html")

  def test_opens_every_section_on_a_page_outside_files_mode = assert_equal titles("docs/how-to/release_md.html"), opened("docs/how-to/release_md.html")

  def test_opens_every_section_on_a_class_s_page = assert_equal titles("Shop.html"), opened("Shop.html")

  private def opened(path) = sidebar(path).scan(%r{<details class="nav-section-collapsible"( open)?><summary class="nav-section-header"><span class="nav-section-icon">.*?</span><span class="nav-section-title">([^<]+)</span>}).filter_map { |open, title| title if open }

  private def titles(path) = sidebar(path).scan(%r{<span class="nav-section-title">([^<]+)</span>}).flatten

  private def sidebar(path) = File.read(File.join(@site, "v1.2", path))[%r{<nav id="sidebar-navigation".*?</nav>}m].gsub(/>\s+</, "><")
end
