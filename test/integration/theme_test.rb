# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require_relative "../test_helper"

class ThemeTest < Minitest::Test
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

  FILES = {
    "README.md" => "# Shop\n\nThe shop's README.\n",
    "doc/guide.md" => "Read [the start](tour/start.md) first: it has a map.\n\n## The `guide`\n\n### Details\n",
    "doc/tour/start.md" => "# Start here\n",
    "doc/tour/plain.md" => "No heading.\n",
    "doc/tour/rdoc.md" => "# Using [*RDoc*](https://ruby.github.io/rdoc/)\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    "examples/cart/README.md" => "# The cart\n\nRun app.rb.\n",
    "examples/cart/app.rb" => "require \"shop\"\n\n# Prints the cart.\nclass CartApp\n  def run = puts(Shop.cart)\nend\n",
  }.freeze

  TRUNK = Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), FILES)
  NEWEST = Version.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]), FILES)
  OLDER = Version.new("v1.1.0", RDoculous::SiteFolder.new(["v1.1"]), FILES)

  MIT = File.expand_path("../../LICENSES/MIT.txt", __dir__)

  SIDEBAR = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Pages", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]))

  PAGES = %w[index.html README_md.html Shop.html doc/guide_md.html doc/tour/start_md.html doc/tour/plain_md.html doc/index.html doc/tour/index.html examples/index.html examples/cart/index.html examples/cart/README_md.html examples/cart/app_rb.html].freeze

  # Each test builds its own docs. With a shared build, Poka-Yoke Mutation would
  # check the code that renders them with the first test alone.
  def setup
    @site = Dir.mktmpdir("rdoculous-theme-test-")
    switcher = RDoculous::Switcher.new(versions: [TRUNK, NEWEST, OLDER], latest: NEWEST, current: NEWEST)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, sidebar: SIDEBAR), version: NEWEST).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_puts_the_switcher_on_every_page = PAGES.each { assert_includes read(it), '<nav class="rdoculous-versions" aria-label="Versions">', it }

  def test_puts_the_switcher_right_after_the_header_outside_the_sidebar = PAGES.each { assert_match %r{</header>\s*<nav class="rdoculous-versions"}, read(it), it }

  def test_puts_aliki_s_header_the_switcher_and_the_sidebar_s_button_in_one_bar = PAGES.each do |page|
    bar = read(page)[%r{<div class="rdoculous-bar">\s*<header class="top-navbar">.*?</header>\s*<nav class="rdoculous-versions".*?</nav>\s*<div id="sidebar-navigation-toggle".*?</div>\s*</div>}m]

    assert bar, page
    assert_equal bar.scan('id="sidebar-navigation-toggle"'), read(page).scan('id="sidebar-navigation-toggle"'), page
  end

  def test_measures_the_bar_right_after_it_for_the_rules_that_need_its_height
    property = read("rdoculous.css")[/--layout-header-height: var\((--[\w-]+)/, 1]

    PAGES.each { assert_match %r{</div>\s*</div>\s*<script>[^<]*setProperty\('#{property}'}, read(it), it }
  end

  def test_shows_the_project_s_name_without_a_version_in_the_header_beside_the_switcher = PAGES.each { assert_match %r{class="navbar-brand">\s*Shop\s*</a>}, read(it), it }

  def test_keeps_the_version_in_the_title_of_each_page = PAGES.each { assert_match(%r{<title>(.* - )?Shop v1\.2\.1</title>}, read(it), it) }

  def test_keeps_aliki_s_partials_it_doesn_t_change = PAGES.each { assert_includes read(it), '<footer class="site-footer">', it }

  def test_shows_the_version_of_the_page_in_the_switcher = assert_includes read("doc/guide_md.html"), "<summary>v1.2.1</summary>"

  def test_links_the_switcher_to_each_version_marking_the_latest = assert_equal(
    [["../../../trunk/index.html", "false", "trunk"], ["../../../v1.2/index.html", "true", "v1.2.1 (latest)"], ["../../../v1.1/index.html", "false", "v1.1.0"]],
    read("doc/tour/start_md.html").scan(%r{<li><a href="([^"]+)" aria-current="(true|false)">([^<]+)</a></li>})
  )

  def test_links_the_switcher_from_the_main_page = assert_includes read("index.html"), '<a href="../v1.1/index.html" aria-current="false">v1.1.0</a>'

  def test_writes_the_main_page_at_its_file_s_page_too = assert_includes read("README_md.html"), "The shop&#39;s README."

  def test_titles_the_main_page_s_copy_as_its_file = assert_includes read("README_md.html"), "<title>README - Shop v1.2.1</title>"

  def test_writes_an_index_of_the_examples_that_links_each_folder_s_index = assert_includes read("examples/index.html"), '<li><a href="cart/index.html">cart/</a></li>'

  def test_titles_an_index_by_its_folder_s_path = assert_includes read("examples/cart/index.html"), "<title>examples/cart - Shop v1.2.1</title>"

  def test_lists_the_pages_of_a_folder_of_examples_on_its_index = assert_includes read("examples/cart/index.html").delete("\n"), '<li><a href="README_md.html">The cart</a></li><li><a href="app_rb.html"><code>app.rb</code></a></li>'

  def test_writes_an_index_of_a_folder_of_guides_that_links_its_pages_and_folders = assert_includes read("doc/index.html").delete("\n"), '<li><a href="guide_md.html">The guide</a></li><li><a href="tour/index.html">tour/</a></li>'

  def test_writes_an_index_of_a_folder_in_a_folder_of_guides = assert_includes read("doc/tour/index.html"), "<title>doc/tour - Shop v1.2.1</title>"

  def test_lists_pages_by_the_text_of_their_first_heading = assert_includes read("index.html"), %(<a href="./doc/guide_md.html">The guide</a>)

  def test_lists_a_page_by_its_heading_without_the_links_in_it = assert_includes read("index.html"), %(<a href="./doc/tour/rdoc_md.html">Using RDoc</a>)

  def test_lists_a_page_with_no_heading_by_its_name = assert_includes read("index.html"), %(<a href="./doc/tour/plain_md.html">plain</a>)

  def test_nests_pages_by_folder = assert_includes read("index.html").delete("\n"), '<li><details><summary>Tour</summary><ul class="link-list"><li><a href="./doc/tour/plain_md.html">plain</a></li>'

  def test_writes_each_folder_s_name_in_the_sidebar_without_a_link = %w[doc/tour/start_md.html examples/cart/app_rb.html].each { refute_includes sidebar(it), "<summary><a", it }

  def test_lists_the_examples_in_the_docs_sidebar_but_not_in_the_search
    assert_includes read("index.html"), %(<a href="./examples/cart/app_rb.html">App</a>)
    refute_path_exists File.join(@site, "v1.2", "examples", "cart", "README.md")
    assert_empty search.select { it["path"].include?("examples") }
  end

  def test_lists_the_examples_in_the_pages_section_without_a_section_of_their_own = assert_equal ["Pages", "Classes and Modules"], read("doc/tour/start_md.html")[%r{<nav id="sidebar-navigation".*?</nav>}m].scan(%r{<span class="nav-section-title">([^<]+)</span>}).flatten

  def test_titles_each_page_of_an_example_as_any_other_page = assert_includes read("examples/cart/README_md.html"), "<title>README - Shop v1.2.1</title>"

  def test_gives_an_example_s_page_the_sidebar_every_page_has = assert_equal sidebar("index.html"), sidebar("examples/cart/app_rb.html").gsub("../../", "./")

  def test_leads_an_example_s_search_to_the_version_s_index_of_the_reference
    source = read("examples/cart/app_rb.html")[/src="([^"?]+search_data\.js)/, 1]

    assert_equal File.join(@site, "v1.2", "js", "search_data.js"), File.expand_path(source, File.join(@site, "v1.2", "examples", "cart"))
  end

  def test_writes_no_link_back_to_the_docs = PAGES.each { refute_includes read(it), "docs-section", it }

  def test_indexes_the_examples_folder_as_any_folder_of_pages = assert_match %r{<h1>examples</h1>.*<ul>\n<li><a href="cart/index\.html">cart/</a></li>\n</ul>}m, read("examples/index.html")

  def test_lists_the_classes_and_modules_in_the_docs = assert_includes read("doc/guide_md.html"), "classindex-section"

  def test_lists_the_main_page_at_its_file_s_page = assert_includes read("doc/guide_md.html"), %(<li><a href="../README_md.html">Shop</a></li>)

  def test_marks_the_main_page_s_file_as_the_page_being_read_on_the_main_page = assert_includes read("index.html"), %(<a href="./README_md.html" aria-current="page">Shop</a>)

  def test_marks_the_page_being_read_in_the_sidebar = assert_includes read("doc/tour/start_md.html"), %(<a href="../../doc/tour/start_md.html" aria-current="page">Start here</a>)

  def test_opens_the_pages_on_a_page = assert_includes read("doc/guide_md.html"), '<details class="nav-section-collapsible" open>'

  def test_opens_the_pages_on_a_class_s_page = refute_includes read("Shop.html"), '<details class="nav-section-collapsible">'

  def test_shows_a_ruby_example_s_leading_comment_then_its_source = assert_match %r{<p>Prints the cart.</p>.*<h2 id="source">.*<pre class="ruby"><span class="ruby-identifier">require</span>}m, read("examples/cart/app_rb.html")

  def test_describes_a_ruby_example_by_its_leading_comment = assert_includes read("examples/cart/app_rb.html"), '<meta property="og:description" content="Prints the cart.">'

  def test_describes_a_markdown_page_by_its_first_paragraph_whole = assert_includes read("doc/guide_md.html"), '<meta property="og:description" content="Read the start first: it has a map.">'

  def test_documents_the_classes_of_an_example_beside_the_page_of_its_source = assert_path_exists File.join(@site, "v1.2", "CartApp.html")

  def test_lists_the_examples_by_folder_in_the_docs_sidebar_marking_the_one_being_read = assert_includes read("examples/cart/app_rb.html").delete("\n"),
    '<li><details open><summary>Cart</summary><ul class="link-list">' \
      '<li><a href="../../examples/cart/README_md.html">The cart</a></li><li><a href="../../examples/cart/app_rb.html" aria-current="page">App</a></li>'

  def test_finds_only_the_reference_in_the_search = assert_equal [%w[CartApp class], %w[Shop module], %w[run instance_method]], search.map { it.values_at("name", "type") }

  def test_styles_every_page_with_rdoculous_s_stylesheet = PAGES.each { assert_includes read(it), "rdoculous.css", it }

  def test_writes_rdoculous_s_script = assert_equal File.read(RDoculous::Theme::SCRIPT), read("rdoculous.js")

  def test_links_rdoculous_s_script_from_every_page_to_a_file_the_run_wrote = PAGES.each do |page|
    source = read(page)[%r{<script src="([^"?]+rdoculous\.js)\?v=#{Regexp.escape(RDoculous::VERSION)}" data-libraries="[^"]+" defer></script>}, 1]

    assert_path_exists File.expand_path(source, File.join(@site, "v1.2", File.dirname(page))), page
  end

  def test_leads_rdoculous_s_script_to_the_site_s_libraries_from_the_page = {
    "index.html" => "../libraries",
    "doc/tour/start_md.html" => "../../../libraries",
    "examples/cart/app_rb.html" => "../../../libraries",
  }.each { |page, libraries| assert_includes read(page), %(data-libraries="#{libraries}"), page }

  def test_links_rdoculous_s_script_after_the_bar = PAGES.each { assert_match %r{</div>\s*<script>[^<]*</script>\s*<script src="[^"]*rdoculous\.js}, read(it), it }

  def test_writes_the_license_notice_that_aliki_s_files_ask_for_beside_them
    assert_path_exists File.join(@site, "v1.2", "css", "rdoc.css")
    assert_equal squeeze(File.read(MIT)[/Permission is hereby.*/m]), squeeze(read("aliki-license.txt")[/Permission is hereby.*/m])
  end

  def test_writes_aliki_s_files_once_for_the_version_examples_and_all = refute_path_exists File.join(@site, "v1.2", "examples", "css")

  def test_says_in_the_notice_what_rdoc_says_of_aliki_s_license
    sentence = "Aliki was written by Stan Lo and is included under the MIT license"

    assert_includes File.read(File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "LEGAL.rdoc")), sentence
    assert_includes read("aliki-license.txt"), sentence
  end

  def test_writes_the_license_notice_that_rdoculous_s_files_ask_for_beside_them
    assert_equal squeeze(File.read(MIT)[/Permission is hereby.*/m]), squeeze(read("rdoculous-license.txt")[/Permission is hereby.*/m])
    assert_includes read("rdoculous-license.txt"), "Copyright (c) 2026 setdef"
  end

  def test_writes_rdoculous_s_stylesheet = assert_equal File.read(RDoculous::Theme::STYLESHEET), read("rdoculous.css")

  private def read(path) = File.read(File.join(@site, "v1.2", path))

  private def squeeze(text) = text.gsub(/\s+/, " ")

  private def sidebar(path) = read(path)[%r{<nav id="sidebar-navigation".*?</nav>}m].sub(' aria-current="page"', "").gsub("<details open>", "<details>")

  private def search = JSON.parse(read("js/search_data.js").delete_prefix("var search_data = ").delete_suffix(";")).fetch("index")
end

class ThemeOfAMainPageInAFolderTest < Minitest::Test
  MAIN = Struct.new(:files) do
    def main_page = RDoculous::MainPage.new(names: ["profile/README.md"])
    def copies(paths) = files.slice(*paths)
    def hosting = RDoculous::NoHosting::NONE
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def documented = files
    def publishable = RDoculous::PublishableFiles.new(listed: files.keys, sources: RDoculous::Sources::DEFAULT)
    def supplies = RDoculous::Supplies::NONE
    def summary = nil
    def released? = true
    def label = "trunk"
    def folder = RDoculous::SiteFolder.new(["trunk"])
  end

  VERSION = MAIN.new({ "profile/README.md" => "# Profile\n\nAbout me.\n", "doc/guide.md" => "# Guide\n" })

  def setup
    @site = Dir.mktmpdir("rdoculous-theme-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, sidebar: ThemeTest::SIDEBAR), version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_marks_the_main_page_s_file_on_the_main_page = assert_includes read("index.html"), %(<a href="./profile/README_md.html" aria-current="page">Profile</a>)

  def test_opens_the_folders_that_hold_the_main_page_s_file_on_the_main_page = assert_includes read("index.html").delete("\n"), "<details open><summary>Profile</summary>"

  def test_has_the_list_of_classes_of_docs_without_any_as_aliki_does = assert_match %r{<div id="classindex-section" class="nav-section">.*?<span class="nav-section-title">Classes and Modules</span>}m, read("doc/guide_md.html")

  private def read(path) = File.read(File.join(@site, "trunk", path))
end

class ThemeOfOneVersionTest < Minitest::Test
  VERSION = ThemeTest::Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), ThemeTest::FILES)

  def setup
    @site = Dir.mktmpdir("rdoculous-theme-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, sidebar: ThemeTest::SIDEBAR), version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_offers_no_switcher_when_there_is_no_other_version = ThemeTest::PAGES.each { refute_includes read(it), "rdoculous-versions", it }

  def test_measures_no_bar_when_aliki_s_header_keeps_its_height = ThemeTest::PAGES.each { refute_includes read(it), "--rdoculous-bar-height", it }

  def test_keeps_the_sidebar_s_button = ThemeTest::PAGES.each { assert_includes read(it), 'id="sidebar-navigation-toggle"', it }

  private def read(path) = File.read(File.join(@site, "trunk", path))
end
