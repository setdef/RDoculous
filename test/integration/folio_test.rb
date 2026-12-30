# frozen_string_literal: true

require "json"
require_relative "../test_helper"
require_relative "../support/cart_source"
require_relative "../support/themed_docs"

class FolioTest < Minitest::Test
  FILES = ThemedDocs::FILES.merge(
    "lib/shop/cart.rb" => CartSource::RUBY,
    "lib/shop/kettle.rb" => "module Shop\n  # = Shop::Kettle\n  #\n  # Boils water.\n  #\n  # == Kettle\n  class Kettle\n  end\nend\n",
    "lib/shop/cup.rb" => "module Shop\n  # = Cups\n  #\n  # Holds tea.\n  class Cup\n  end\nend\n"
  ).freeze

  NEWEST = VersionInMemory.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]), FILES, sources: ThemedDocs::SOURCES)

  PAGES = [*ThemedDocs::PAGES, "Shop/Cart.html"].freeze

  TEMPLATE_IDS = %w[content search-field search-results index folio-ancestors-heading folio-contents-heading].freeze

  def setup
    @site = Dir.mktmpdir("rdoculous-folio-test-")
    switcher = RDoculous::Switcher.new(versions: [ThemedDocs::TRUNK, NEWEST, ThemedDocs::OLDER], latest: NEWEST, current: NEWEST)
    @notes = RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, style:, sidebar: ThemedDocs::SIDEBAR), version: NEWEST).write(@site)
    RDoculous::Theme::Folio.beside_versions.each { it.write(@site) }
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_renders_every_page_in_folio_s_templates = PAGES.each { assert_includes read(it), '<header class="folio-head">', it }

  def test_names_the_project_in_the_running_head = assert_includes read("doc/guide_md.html"), '<a class="folio-project" href="../index.html">Shop</a>'

  def test_links_each_version_marking_the_current_and_the_latest = assert_equal(
    [%w[../../trunk/index.html trunk], ['../../v1.2/index.html" aria-current="true', 'v1.2.1 <span class="folio-note">latest</span>']],
    read("doc/guide_md.html")[%r{<nav class="folio-versions".*?</nav>}m].scan(%r{<li><a href="([^>]+)">(.*?)</a></li>}).first(2)
  )

  def test_lists_every_version_under_all_versions_when_some_aren_t_shown = assert_includes read("index.html").delete("\n"), '<summary>All versions</summary>          <ul>            <li><a href="../trunk/index.html">trunk</a></li>'

  def test_links_the_style_sheet_and_scripts_from_every_page_to_files_of_the_site = PAGES.each do |page|
    read(page).scan(/(?:href|src)="([^"?]+\.(?:css|js))\?/).flatten.each do |asset|
      assert_path_exists File.expand_path(asset, File.join(@site, "v1.2", File.dirname(page))), "#{page}: #{asset}"
    end
  end

  def test_links_the_code_colors_then_folio_s_style_sheet_and_none_of_aliki_s = assert_equal %w[../../theme/code-colors.css ../../theme/folio.css], read("doc/guide_md.html").scan(/<link href="([^"?]+)[^"]*" rel="stylesheet">/).flatten

  def test_preloads_the_font_it_sets_text_in = assert_includes read("doc/guide_md.html"), '<link rel="preload" href="../../theme/fonts/archivo-latin-wght-normal.woff2" as="font"'

  def test_leads_rdoculous_s_script_to_the_site_s_libraries_from_the_page = assert_includes read("doc/tour/start_md.html"), %(data-libraries="../../../libraries")

  def test_writes_aliki_s_search_and_its_index = %w[js/search_controller.js js/search_ranker.js js/search_navigation.js js/search_data.js aliki-license.txt].each { assert_path_exists File.join(@site, "v1.2", it) }

  def test_leaves_the_theme_s_files_out_of_the_version_s_folder = %w[fonts folio.css code-colors.css a11y-syntax-highlighting-license.txt js/theme.js].each { refute_path_exists File.join(@site, "v1.2", it) }

  def test_marks_the_page_being_read_in_the_index = assert_includes read("doc/tour/start_md.html"), %(<a href="../../doc/tour/start_md.html" aria-current="page">Start here</a>)

  def test_lets_a_file_s_path_break_after_each_folder = assert_includes read("Shop/Cart.html"), "<code>lib/<wbr>shop/<wbr>cart.rb</code>"

  def test_marks_the_class_being_read_in_the_index = assert_includes read("Shop/Cart.html"), %(<a href="../Shop/Cart.html" aria-current="page"><code>::Cart</code></a>)

  def test_opens_the_namespace_of_the_class_being_read_in_the_index = assert_includes read("Shop/Cart.html").delete("\n"), %(<li><details open><summary><a href="../Shop.html"><code>Shop</code></a></summary>)

  def test_gives_a_class_page_every_id_that_rdoculous_notes_for_it
    page = RDoculous::HtmlPage::Tag.all(read("Shop/Cart.html")).flat_map(&:anchors)

    assert_equal @notes.anchors.fetch("v1.2/Shop/Cart.html").sort, (page - TEMPLATE_IDS).sort
  end

  def test_sets_each_member_s_ruby_code_beside_it = assert_includes read("Shop/Cart.html"), '<a class="folio-code" href="#method-c-empty">::empty</a>'

  def test_lists_the_members_in_the_page_s_contents = assert_includes read("Shop/Cart.html"), '<li><a href="#method-i-add">#add</a></li>'

  def test_opens_each_method_s_source_from_its_own_id = assert_includes read("Shop/Cart.html"), '<details class="folio-source" id="add-source"><summary>Source</summary>'

  def test_leaves_out_a_leading_heading_that_repeats_the_class_s_full_name
    kettle = read("Shop/Kettle.html")

    refute_includes kettle, ">Shop::Kettle</a></h1>"
    assert_includes kettle, "<p>Boils water.</p>"
  end

  def test_keeps_a_later_heading_that_repeats_the_class_s_name = assert_includes read("Shop/Kettle.html"), "<code>Kettle</code></a></a></h2>"

  def test_keeps_a_leading_heading_with_any_other_text = assert_includes read("Shop/Cup.html"), ">Cups</a></h1>"

  def test_names_the_version_in_the_colophon = assert_includes read("doc/guide_md.html"), "<p><b>Shop</b> v1.2.1, the latest release</p>"

  private def style = RDoculous::Theme::Style.new(theme: RDoculous::Theme::Folio, sheets: [])

  private def read(path) = File.read(File.join(@site, "v1.2", path))
end

class FolioFilesTest < Minitest::Test
  def setup
    @site = Dir.mktmpdir("rdoculous-folio-test-")
    RDoculous::Theme::Folio.beside_versions.each { it.write(@site) }
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_writes_the_fonts_with_their_licenses = %w[fonts/archivo-latin-wght-normal.woff2 fonts/jetbrains-mono-latin-wght-normal.woff2 fonts/licenses/Archivo-OFL.txt fonts/licenses/JetBrainsMono-OFL.txt].each { assert_path_exists File.join(@site, "theme", it) }

  def test_writes_the_notice_of_the_code_colors_license_beside_the_style_sheet = assert_includes File.read(File.join(@site, "theme", "a11y-syntax-highlighting-license.txt")), "Copyright (c) 2017 Eric Bailey"

  def test_writes_the_notice_of_rdoculous_s_license_beside_the_style_sheet = assert_includes File.read(File.join(@site, "theme", "rdoculous-license.txt")), "Copyright (c) 2026 setdef"

  def test_finds_each_font_its_style_sheet_loads_beside_the_style_sheet
    fonts = File.read(File.join(@site, "theme", "folio.css")).scan(%r{url\("(fonts/[^"]+)"\)}).flatten

    refute_empty fonts
    fonts.each { assert_path_exists File.join(@site, "theme", it) }
  end

  # A display on images would stop a README's badges from sitting side by side,
  # as they do on GitHub.
  def test_flows_a_page_s_images_in_a_line = refute_includes File.read(File.join(@site, "theme", "folio.css"))[/^\.folio-column img\s*\{[^}]*\}/], "display"

  def test_fits_a_video_to_the_width_of_the_column = assert_includes File.read(File.join(@site, "theme", "folio.css"))[/^\.folio-column video\s*\{[^}]*\}/], "max-width: min(100%, var(--folio-measure)); height: auto;"

  def test_lets_code_tables_and_diagrams_in_a_list_reach_past_its_measure = assert_includes File.read(File.join(@site, "theme", "folio.css")), ".folio-column :is(li, dd) > :is(pre, .rdoculous-table, .rdoculous-diagram) { margin-right: calc(-1 * var(--folio-spare)); }"

  # The box, its right margin, and the space after it have to be as wide as the
  # indent that its left margin takes it into, or the lines of a task start apart.
  def test_hangs_the_box_of_a_task_in_the_indent_of_its_list
    css = File.read(File.join(@site, "theme", "folio.css"))

    assert_match(/:is\(ul, ol\) \{[^}]*padding-left: var\(--folio-indent\);/, css)
    assert_match(/input\[type="checkbox"\] \{[^}]*\bwidth: ([\d.]+em);.*?input\.task-list-item-checkbox \{\s*margin-right: calc\(var\(--folio-indent\) - \1 - 0\.21em\);\s*margin-left: calc\(-1 \* var\(--folio-indent\)\);/m, css)
  end

  # A box that follows words in its item is the first child too, so only the
  # class tells a task's box apart.
  def test_moves_nothing_for_a_box_that_is_no_task_s
    css = File.read(File.join(@site, "theme", "folio.css"))

    assert_includes css, "li:has(> .task-list-item-checkbox, > p:first-child > .task-list-item-checkbox) { list-style: none; }"
    refute_match(/checkbox[^{,]*:first-child|text-indent: calc/, css)
  end
end

class FolioOfOneVersionTest < Minitest::Test
  VERSION = VersionInMemory.new("trunk", RDoculous::SiteFolder.new(["trunk"]), ThemedDocs::FILES.reject { |path, _| path.end_with?(".rb") }, sources: ThemedDocs::SOURCES)

  def setup
    @site = Dir.mktmpdir("rdoculous-folio-test-")
    switcher = RDoculous::Switcher.new(versions: [VERSION], latest: VERSION, current: VERSION)
    style = RDoculous::Theme::Style.new(theme: RDoculous::Theme::Folio, sheets: [])
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, style:), version: VERSION).write(@site)
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_offers_no_versions_when_there_is_no_other = %w[index.html doc/guide_md.html].each { refute_includes read(it), "folio-versions", it }

  def test_lists_no_classes_when_the_docs_have_none = refute_includes read("doc/guide_md.html"), "Classes and modules"

  private def read(path) = File.read(File.join(@site, "trunk", path))
end

class FolioFrontPageTest < Minitest::Test
  Release = Data.define(:label, :folder) do
    def semver = label
    def gem_version = label
  end

  LATEST = Release.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]))

  def test_links_folio_s_style_sheets_from_the_theme_s_folder_and_the_project_s_from_the_latest_version_s = Dir.mktmpdir do |site|
    switcher = RDoculous::Switcher.new(versions: [LATEST], latest: LATEST, current: nil)
    look = RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, style: RDoculous::Theme::Style.new(theme: RDoculous::Theme::Folio, sheets: ["/sheets/custom.css"]))
    RDoculous::Index.new(look:, template: RDoculous::IndexTemplate::DEFAULT).write(site)

    assert_equal %w[theme/code-colors.css theme/folio.css v1.2/custom.css], File.read(File.join(site, "index.html")).scan(/<link href="([^"]+)"/).flatten
  end

  def test_writes_the_color_scheme_script_that_its_front_page_loads = Dir.mktmpdir do |site|
    RDoculous::Theme::Folio.beside_versions.each { it.write(site) }

    assert_path_exists File.join(site, RDoculous::Theme::Folio.head_links(RDoculous::SiteFolder::ROOT, RDoculous::SiteFolder::ROOT).scheme_scripts.fetch(0))
  end
end
