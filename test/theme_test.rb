# frozen_string_literal: true

require "json"
require_relative "test_helper"

class ThemeTest < Minitest::Test
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
  end

  FILES = {
    "README.md" => "# Shop\n\nThe shop's README.\n",
    "doc/guide.md" => "Read this first.\n\n## The `guide`\n\n### Details\n",
    "doc/tour/start.md" => "# Start here\n",
    "doc/tour/plain.md" => "No heading.\n",
    "doc/tour/rdoc.md" => "# Using [*RDoc*](https://ruby.github.io/rdoc/)\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    "examples/cart/README.md" => "# The cart\n\nRun app.rb.\n",
    "examples/cart/app.rb" => "require \"shop\"\n\n# Prints the cart.\nclass CartApp\n  def run = puts(Shop.cart)\nend\n",
  }.freeze

  TRUNK = Version.new("trunk", "trunk", FILES)
  NEWEST = Version.new("v1.2.1", "v1.2", FILES)
  OLDER = Version.new("v1.1.0", "v1.1", FILES)

  MIT = File.expand_path("../LICENSES/MIT.txt", __dir__)

  PAGES = %w[index.html README_md.html Shop.html doc/guide_md.html doc/tour/start_md.html doc/tour/plain_md.html doc/index.html doc/tour/index.html examples/index.html examples/cart/index.html examples/cart/README_md.html examples/cart/app_rb.html].freeze

  # Each test builds the docs, and none shares a build made before it, so a
  # change to the code that renders them changes what each test reads.
  def setup
    @site = Dir.mktmpdir("rdoculous-theme-test-")
    switcher = RDoculous::Switcher.new(versions: [TRUNK, NEWEST, OLDER], latest: NEWEST, current: NEWEST)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: []), version: NEWEST).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_puts_the_switcher_on_every_page = PAGES.each { assert_includes read(it), '<nav class="rdoculous-versions" aria-label="Versions">', it }

  def test_puts_the_switcher_right_after_the_header_outside_the_sidebar = PAGES.each { assert_match %r{</header>\s*<nav class="rdoculous-versions"}, read(it), it }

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

  def test_titles_an_index_by_its_folder_s_path = assert_includes read("examples/cart/index.html"), "<title>examples/cart - Shop v1.2.1 examples</title>"

  def test_lists_the_pages_of_a_folder_of_examples_on_its_index = assert_includes read("examples/cart/index.html").delete("\n"), '<li><a href="README_md.html">The cart</a></li><li><a href="app_rb.html"><code>app.rb</code></a></li>'

  def test_writes_an_index_of_a_folder_of_guides_that_links_its_pages_and_folders = assert_includes read("doc/index.html").delete("\n"), '<li><a href="guide_md.html">The guide</a></li><li><a href="tour/index.html">tour/</a></li>'

  def test_writes_an_index_of_a_folder_in_a_folder_of_guides = assert_includes read("doc/tour/index.html"), "<title>doc/tour - Shop v1.2.1</title>"

  def test_lists_pages_by_the_text_of_their_first_heading = assert_includes read("index.html"), %(<a href="./doc/guide_md.html">The guide</a>)

  def test_lists_a_page_by_its_heading_without_the_links_in_it = assert_includes read("index.html"), %(<a href="./doc/tour/rdoc_md.html">Using RDoc</a>)

  def test_lists_a_page_with_no_heading_by_its_name = assert_includes read("index.html"), %(<a href="./doc/tour/plain_md.html">plain</a>)

  def test_nests_pages_by_folder = assert_includes read("index.html").delete("\n"), '<li><details><summary><a href="./doc/tour/index.html">Tour</a></summary><ul class="link-list"><li><a href="./doc/tour/plain_md.html">plain</a></li>'

  def test_leads_each_folder_s_link_in_the_sidebar_to_a_page_that_exists = { "doc/tour/start_md.html" => %w[../../doc/index.html ../../doc/tour/index.html], "examples/cart/app_rb.html" => %w[../cart/index.html] }.each do |from, links|
    assert_equal links, read(from).scan(/<summary><a href="([^"]+)">/).flatten
    links.each { assert_path_exists File.expand_path(it, File.dirname(File.join(@site, "v1.2", from))), it }
  end

  def test_leaves_the_examples_out_of_the_docs_pages_and_search
    refute_includes read("index.html"), "app_rb.html"
    refute_path_exists File.join(@site, "v1.2", "examples", "cart", "README.md")
    assert_empty search.select { it["path"].include?("examples") }
  end

  def test_lists_each_example_in_the_docs_examples_section_linked_to_its_readme_in_the_viewer
    section = read("doc/tour/start_md.html")[%r{<div id="examples-section".*?</div>}m].to_s.delete("\n")

    assert_includes section, '<span class="nav-section-title">Examples</span>'
    assert_includes section, '<ul class="nav-list"><li><a href="../../examples/cart/README_md.html">The cart</a></li></ul>'
    assert_path_exists File.join(@site, "v1.2", "examples/cart/README_md.html")
  end

  def test_titles_each_page_of_the_viewer_as_the_examples = assert_includes read("examples/cart/README_md.html"), "<title>README - Shop v1.2.1 examples</title>"

  def test_links_each_page_of_the_viewer_back_to_the_docs = { "examples/cart/app_rb.html" => "../../index.html", "examples/index.html" => "../index.html" }.each do |from, href|
    assert_includes read(from), %(<a href="#{href}">Back to the docs</a>)
    assert_path_exists File.expand_path(href, File.dirname(File.join(@site, "v1.2", from)))
  end

  def test_indexes_the_examples_on_the_viewer_s_main_page_without_a_readme_in_examples = assert_includes read("examples/index.html").delete("\n"), '<h1>examples</h1><ul><li><a href="cart/index.html">cart/</a></li></ul>'

  def test_heads_the_viewer_s_link_back_as_the_docs = assert_match(
    %r{<div id="docs-section" class="nav-section">.*?<span class="nav-section-title">Docs</span>}m, read("examples/cart/app_rb.html")
  )

  def test_leaves_the_empty_classes_and_modules_section_out_of_the_viewer = refute_includes read("examples/cart/app_rb.html"), "classindex-section"

  def test_lists_the_classes_and_modules_in_the_docs = assert_includes read("doc/guide_md.html"), "classindex-section"

  def test_keeps_the_examples_section_out_of_the_viewer = refute_includes read("examples/cart/app_rb.html"), "examples-section"

  def test_keeps_the_back_link_out_of_the_docs = refute_includes read("doc/guide_md.html"), "docs-section"

  def test_leaves_the_main_page_out_of_the_pages = refute_includes read("doc/guide_md.html"), '<li><a href="../index.html">'

  def test_marks_the_page_being_read_in_the_sidebar = assert_includes read("doc/tour/start_md.html"), %(<a href="../../doc/tour/start_md.html" aria-current="page">Start here</a>)

  def test_opens_the_pages_on_a_page = assert_includes read("doc/guide_md.html"), '<details class="nav-section-collapsible" open>'

  def test_folds_the_pages_on_a_class_s_page = assert_includes read("Shop.html"), '<details class="nav-section-collapsible">'

  def test_shows_a_ruby_example_s_leading_comment_then_its_source = assert_match %r{<p>Prints the cart.</p>.*<h2 id="source">.*<pre class="ruby"><span class="ruby-identifier">require</span>}m, read("examples/cart/app_rb.html")

  def test_describes_a_ruby_example_by_its_leading_comment = assert_includes read("examples/cart/app_rb.html"), '<meta property="og:description" content="Prints the cart.">'

  def test_leaves_the_classes_of_an_example_out_of_the_reference = refute_path_exists File.join(@site, "v1.2", "CartApp.html")

  def test_lists_the_examples_by_folder_in_the_viewer_marking_the_one_being_read = assert_includes read("examples/cart/app_rb.html").delete("\n"),
    '<li><details open><summary><a href="../cart/index.html">Cart</a></summary><ul class="link-list">' \
      '<li><a href="../cart/README_md.html">The cart</a></li><li><a href="../cart/app_rb.html" aria-current="page"><code>app.rb</code></a></li>'

  def test_finds_each_example_in_the_viewer_s_search_by_its_path_in_the_version = assert_equal(
    [["examples/cart/README.md", "examples/cart/README.md", "cart/README_md.html"], ["examples/cart/app.rb", "examples/cart/app.rb", "cart/app_rb.html"]],
    search("examples/").select { it["type"] == "example" }.map { it.values_at("name", "full_name", "path") }
  )

  def test_finds_only_the_examples_in_the_viewer_s_search = assert_equal %w[example], search("examples/").map { it["type"] }.uniq

  def test_shows_a_snippet_of_each_example_in_the_search = assert_includes search("examples/").find { it["path"] == "cart/README_md.html" }["snippet"], "Run app.rb."

  def test_finds_each_guide_in_the_search_by_its_title = assert_equal(
    [["The guide", "The guide", "doc/guide_md.html"], ["plain", "plain", "doc/tour/plain_md.html"], ["Using RDoc", "Using RDoc", "doc/tour/rdoc_md.html"], ["Start here", "Start here", "doc/tour/start_md.html"]],
    search.select { it["type"] == "guide" }.map { it.values_at("name", "full_name", "path") }
  )

  def test_shows_a_snippet_of_each_guide_in_the_search = assert_includes search.find { it["path"] == "doc/guide_md.html" }["snippet"], "Read this first."

  def test_keeps_the_classes_and_methods_in_the_search = assert_equal %w[Shop], search.reject { %w[example guide].include?(it["type"]) }.map { it["name"] }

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

  def test_links_rdoculous_s_script_after_the_switcher = PAGES.each { assert_match %r{</nav>\s*<script src="[^"]*rdoculous\.js}, read(it), it }

  def test_writes_the_license_notice_that_aliki_s_files_ask_for_beside_them
    assert_path_exists File.join(@site, "v1.2", "css", "rdoc.css")
    assert_equal squeeze(File.read(MIT)[/Permission is hereby.*/m]), squeeze(read("aliki-license.txt")[/Permission is hereby.*/m])
  end

  def test_writes_the_license_notice_into_the_examples_viewer_too_since_it_has_aliki_s_files_of_its_own
    assert_path_exists File.join(@site, "v1.2", "examples", "css", "rdoc.css")
    assert_equal read("aliki-license.txt"), read("examples/aliki-license.txt")
  end

  def test_says_in_the_notice_what_rdoc_says_of_aliki_s_license
    sentence = "Aliki was written by Stan Lo and is included under the MIT license"

    assert_includes File.read(File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "LEGAL.rdoc")), sentence
    assert_includes read("aliki-license.txt"), sentence
  end

  def test_writes_rdoculous_s_stylesheet = assert_equal File.read(RDoculous::Theme::STYLESHEET), read("rdoculous.css")

  def test_lays_out_the_front_page_without_aliki_s_grid = assert_match(/body\.rdoculous-front-page\s*\{\s*display:\s*block;/, read("rdoculous.css"))

  def test_colors_the_scopes_of_a_highlighted_block_with_aliki_s_colors = assert_match(/main \.hl-string\s*\{\s*color:\s*var\(--code-green\)/, read("rdoculous.css"))

  def test_fits_an_image_to_the_width_of_the_page = assert_match(/main img\s*\{[^}]*max-width:\s*100%[^}]*height:\s*auto/m, read("rdoculous.css"))

  def test_fits_a_diagram_to_the_width_of_the_page = assert_match(/\.rdoculous-diagram svg\s*\{[^}]*max-width:\s*100%/, read("rdoculous.css"))

  def test_leaves_the_punctuation_of_a_highlighted_block_in_the_text_s_color = refute_match(/\.hl-punctuation/, read("rdoculous.css"))

  # rdoculous.css repeats Aliki's header height for the phone layout, which
  # adds a row under it, so a move of Aliki's height has to reach the repeat.
  def test_repeats_aliki_s_header_height_in_the_phone_layout
    aliki = read("css/rdoc.css")[/--layout-header-height:\s*([^;]+);/, 1]
    assert_equal aliki, read("rdoculous.css")[/--rdoculous-header-row:\s*([^;]+);/, 1]
  end

  private def read(path) = File.read(File.join(@site, "v1.2", path))

  private def squeeze(text) = text.gsub(/\s+/, " ")

  private def search(folder = "") = JSON.parse(read("#{folder}js/search_data.js").delete_prefix("var search_data = ").delete_suffix(";")).fetch("index")
end

class ThemeOfOneVersionTest < Minitest::Test
  VERSION = ThemeTest::Version.new("trunk", "trunk", ThemeTest::FILES)

  def setup
    @site = Dir.mktmpdir("rdoculous-theme-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: []), version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_offers_no_switcher_when_there_is_no_other_version = ThemeTest::PAGES.each { refute_includes read(it), "rdoculous-versions", it }

  private def read(path) = File.read(File.join(@site, "trunk", path))
end

class ThemeAtTheRootTest < Minitest::Test
  AT_ROOT = ThemeTest::Version.new("trunk", ".", ThemeTest::FILES.merge("doc/tour/start.md" => "# Start here\n\n![The cart](cart.png)\n", "doc/tour/cart.png" => "A picture of the cart.\n"))

  # The site's folder exists before the version's docs are written into it,
  # as the folder that a build writes the site into does.
  def setup
    @site = Dir.mktmpdir("rdoculous-theme-test-")
    switcher = RDoculous::Switcher.new(versions: [AT_ROOT, ThemeTest::NEWEST], latest: ThemeTest::NEWEST, current: AT_ROOT)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(name: "Shop", switcher:, style_sheets: []), version: AT_ROOT).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_writes_the_version_s_docs_into_the_site_s_folder = assert_includes read("index.html"), "The shop&#39;s README."

  def test_publishes_the_image_a_page_shows_at_the_path_the_page_gives = assert_equal "A picture of the cart.\n", read("doc/tour/cart.png")

  def test_leads_the_switcher_to_each_version_from_the_page = {
    "index.html" => %w[index.html v1.2/index.html],
    "doc/tour/start_md.html" => %w[../../index.html ../../v1.2/index.html],
    "examples/cart/app_rb.html" => %w[../../index.html ../../v1.2/index.html],
  }.each { |page, hrefs| assert_equal hrefs, read(page)[%r{<nav class="rdoculous-versions".*?</nav>}m].scan(/<a href="([^"]+)"/).flatten, page }

  def test_leads_rdoculous_s_script_to_the_site_s_libraries_from_the_page = {
    "index.html" => "libraries",
    "doc/tour/start_md.html" => "../../libraries",
    "examples/cart/app_rb.html" => "../../libraries",
  }.each { |page, libraries| assert_includes read(page), %(data-libraries="#{libraries}"), page }

  private def read(path) = File.read(File.join(@site, path))
end
