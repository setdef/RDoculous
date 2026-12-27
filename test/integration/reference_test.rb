# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/cart_source"

class ReferenceTest < Minitest::Test
  Version = Data.define(:files, :others, :main_page) do
    def folder = RDoculous::SiteFolder.new(["v1.2"])
    def label = "v1.2.3"
    def copies(paths) = files.merge(others).slice(*paths)
    def hosting = RDoculous::NoHosting::NONE
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def supplies = RDoculous::Supplies::NONE
    def summary = nil
    def released? = true
  end

  def test_makes_the_readme_the_main_page = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\nThe shop's README.\n", "doc/guide.md" => "# Guide\n" }, site)

    assert_includes File.read(File.join(folder, "index.html")), "The shop&#39;s README."
  end

  def test_makes_the_named_file_the_main_page_and_gives_it_its_own_page_too = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\nThe shop's README.\n", "profile/README.md" => "# The organization\n\nWho we are.\n" }, site, main_page: "profile/README.md")

    assert_includes File.read(File.join(folder, "index.html")), "Who we are."
    assert_includes File.read(File.join(folder, "profile/README_md.html")), "Who we are."
    assert_includes File.read(File.join(folder, "README_md.html")), "The shop&#39;s README."
  end

  def test_makes_the_readme_the_main_page_when_the_version_lacks_the_named_file = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\nThe shop's README.\n" }, site, main_page: "profile/README.md")

    assert_includes File.read(File.join(folder, "index.html")), "The shop&#39;s README."
  end

  def test_leads_the_links_of_a_main_page_in_a_folder_from_its_file_on_both_pages_and_publishes_what_they_show = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n", "profile/README.md" => "# Org\n\n![Logo](images/logo.png)\n" }, site, others: { "profile/images/logo.png" => "logo" }, main_page: "profile/README.md")

    assert_includes File.read(File.join(folder, "index.html")), 'src="profile/images/logo.png"'
    assert_includes File.read(File.join(folder, "profile/README_md.html")), 'src="images/logo.png"'
    assert_equal "logo", File.read(File.join(folder, "profile/images/logo.png"))
  end

  def test_writes_a_version_with_no_readme = in_folder do |site, folder|
    write({ "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n" }, site)

    assert_path_exists File.join(folder, "Shop.html")
  end

  def test_runs_rdoc_quietly = in_folder do |site, _folder|
    assert_silent { write({ "README.md" => "# Shop\n", "lib/shop.rb" => "module Shop\nend\n" }, site) }
  end

  def test_puts_the_title_on_each_page = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n" }, site)

    assert_includes File.read(File.join(folder, "index.html")), "<title>Shop v1.2.3</title>"
  end

  def test_renders_with_rdoculous_s_theme_and_stylesheet = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n" }, site)

    assert_includes File.read(File.join(folder, "index.html")), 'href="./rdoculous.css'
    assert_path_exists File.join(folder, "rdoculous.css")
  end

  def test_links_a_style_sheet_from_every_page_after_rdoculous_s_and_publishes_it = in_folder do |site, folder|
    with_style_sheet("body { color: red; }\n") do |sheet|
      write({ "README.md" => "# Shop\n", "doc/guide.md" => "# Guide\n", "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n" }, site, style_sheets: [sheet])
    end
    pages = Dir.glob("**/*.html", base: folder)

    refute_empty pages
    pages.each { assert_equal %w[rdoculous.css custom.css], File.read(File.join(folder, it)).scan(%r{<link\s+href="[^"]*?/?(rdoculous\.css|custom\.css)\?}).flatten, it }
    assert_equal "body { color: red; }\n", File.read(File.join(folder, "custom.css"))
  end

  def test_links_no_other_style_sheet_without_one = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n" }, site)

    assert_equal %w[rdoculous.css], File.read(File.join(folder, "index.html")).scan(%r{<link\s+href="[^"]*?/?(rdoculous\.css|custom\.css)\?}).flatten
  end

  def test_refuses_a_path_that_leads_out_of_the_version_s_folder = in_folder do |site, folder|
    error = assert_raises(RDoculous::Error) { write({ "../outside.md" => "# Outside\n" }, site) }

    assert_equal "../outside.md names a file outside the version's folder", error.message
  end

  def test_publishes_the_files_its_pages_show_or_link_to_where_they_lead = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\n![The shop](docs/images/shop.webp)\n", "docs/guide.md" => "![A chart](../images/chart.png)\n\n[the prices](prices.csv)\n" }, site,
      others: { "docs/images/shop.webp" => "shop", "images/chart.png" => "chart", "docs/prices.csv" => "prices", "docs/images/unused.png" => "unused" })

    assert_equal({ "docs/images/shop.webp" => "shop", "images/chart.png" => "chart", "docs/prices.csv" => "prices" }, %w[docs/images/shop.webp images/chart.png docs/prices.csv].to_h { [it, File.read(File.join(folder, it))] })
    refute_path_exists File.join(folder, "docs/images/unused.png")
  end

  def test_leads_the_links_of_a_page_in_a_folder_with_a_dot_from_its_file = in_folder do |site, folder|
    write({ "docs/v1.x/old.md" => "# Old\n\n![Logo](logo.png)\n\n[new](new.md)\n", "docs/v1.x/new.md" => "# New\n" }, site, others: { "docs/v1.x/logo.png" => "logo" })
    page = File.read(File.join(folder, "docs/v1_x/old_md.html"))

    assert_includes page, 'src="../v1.x/logo.png"'
    assert_includes page, 'href="./new_md.html"'
    assert_equal "logo", File.read(File.join(folder, "docs/v1.x/logo.png"))
  end

  def test_publishes_the_files_a_raw_html_block_shows_or_links_to = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\n<p align=\"center\"><img src=\"docs/images/logo.png\" alt=\"Shop\"></p>\n\n<p><a href=\"docs/prices.csv\">the prices</a></p>\n" }, site,
      others: { "docs/images/logo.png" => "logo", "docs/prices.csv" => "prices", "docs/images/unused.png" => "unused" })

    assert_equal({ "docs/images/logo.png" => "logo", "docs/prices.csv" => "prices" }, %w[docs/images/logo.png docs/prices.csv].to_h { [it, File.read(File.join(folder, it))] })
    refute_path_exists File.join(folder, "docs/images/unused.png")
  end

  def test_leaves_a_page_rdoc_wrote_in_place_of_a_file_a_page_links_to = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\nThe [static page](index.html).\n" }, site, others: { "index.html" => "The project's own page." })

    refute_equal "The project's own page.", File.read(File.join(folder, "index.html"))
  end

  def test_shows_an_image_with_its_whole_alt_text = in_folder do |site, folder|
    write({ "docs/guide.md" => "![Pym, the red rabbit, sorts the balls.](images/sorting.webp) Pym sorts.\n" }, site, others: { "docs/images/sorting.webp" => "sorting" })

    assert_includes File.read(File.join(folder, "docs/guide_md.html")), %(<img src="images/sorting.webp" alt="Pym, the red rabbit, sorts the balls." /> Pym sorts.)
    assert_path_exists File.join(folder, "docs/images/sorting.webp")
  end

  def test_shows_a_reference_style_image_with_its_whole_alt_text_and_publishes_its_file = in_folder do |site, folder|
    write({ "docs/guide.md" => "![a chart][chart] and ![the cart][]\n\n[chart]: images/chart.png\n[the cart]: /docs/images/cart.png \"The cart\"\n" }, site, others: { "docs/images/chart.png" => "chart", "docs/images/cart.png" => "cart" })

    assert_includes File.read(File.join(folder, "docs/guide_md.html")), %(<img src="images/chart.png" alt="a chart" /> and <img src="images/cart.png" alt="the cart" title="The cart" />)
    assert_equal %w[chart cart], %w[docs/images/chart.png docs/images/cart.png].map { File.read(File.join(folder, it)) }
  end

  def test_shows_an_image_in_a_comment_and_publishes_its_file = in_folder do |site, folder|
    write({ "examples/cart/app.rb" => "# Prints the cart.\n#\n# rdoc-image:../../doc/images/cart.png\nputs 1\n" }, site, others: { "doc/images/cart.png" => "cart" }, sidebar: EXAMPLES)

    assert_includes File.read(File.join(folder, "examples/cart/app_rb.html")), 'src="../../doc/images/cart.png"'
    assert_path_exists File.join(folder, "doc/images/cart.png")
  end

  def test_leaves_an_image_from_the_root_of_the_server_in_a_comment_as_rdoc_does = in_folder do |site, folder|
    write({ "lib/shop.rb" => "# A shop.\n#\n# rdoc-image:/doc/images/cart.png\nmodule Shop\nend\n" }, site, others: { "doc/images/cart.png" => "cart" })

    assert_includes File.read(File.join(folder, "Shop.html")), 'src="/doc/images/cart.png"'
    refute_path_exists File.join(folder, "doc/images/cart.png")
  end

  CART = "module Shop\n  # A cart.\n  class Cart\n  end\nend\n"

  def test_leads_a_link_to_a_source_file_of_the_reference_to_a_copy_of_the_file_beside_its_class_s_page = in_folder do |site, folder|
    write({ "doc/guide.md" => "[the cart](../lib/shop/cart.rb) [its types](../sig/shop/cart.rbs)\n", "lib/shop/cart.rb" => CART, "sig/shop/cart.rbs" => "module Shop\n  class Cart\n  end\nend\n" }, site)

    assert_includes File.read(File.join(folder, "doc/guide_md.html")), %(<a href="../lib/shop/cart.rb">the cart</a> <a href="../sig/shop/cart.rbs">its types</a>)
    assert_equal CART, File.read(File.join(folder, "lib/shop/cart.rb"))
    assert_path_exists File.join(folder, "sig/shop/cart.rbs")
    assert_path_exists File.join(folder, "Shop/Cart.html")
  end

  CART_FILES = { "doc/guide.md" => "[the cart](../lib/shop/cart.rb) [its types](../sig/shop/cart.rbs)\n", "lib/shop/cart.rb" => CART, "sig/shop/cart.rbs" => "module Shop\n  class Cart\n  end\nend\n" }.freeze

  def test_gives_a_source_file_of_the_reference_whose_type_its_section_lists_a_page_beside_its_class_s_page = in_folder do |site, folder|
    write(CART_FILES, site, sidebar: CODE)

    assert_includes File.read(File.join(folder, "lib/shop/cart_rb.html")), "<code>cart.rb</code>"
    assert_includes File.read(File.join(folder, "sig/shop/cart_rbs.html")), "<code>cart.rbs</code>"
    assert_includes File.read(File.join(folder, "Shop/Cart.html")), "A cart."
  end

  def test_leads_a_link_to_a_source_file_of_the_reference_whose_type_its_section_lists_to_its_page = in_folder do |site, folder|
    notes = write(CART_FILES, site, sidebar: CODE)

    assert_includes File.read(File.join(folder, "doc/guide_md.html")), %(<a href="../lib/shop/cart_rb.html">the cart</a> <a href="../sig/shop/cart_rbs.html">its types</a>)
    refute_path_exists File.join(folder, "lib/shop/cart.rb")
    assert_empty RDoculous::Pages.new(site, [notes]).broken_links
  end

  def test_lists_the_page_of_a_source_file_of_the_reference_in_its_section_and_its_class_in_the_reference = in_folder do |site, folder|
    write(CART_FILES, site, sidebar: CODE)
    sidebar = File.read(File.join(folder, "doc/guide_md.html")).delete("\n")

    assert_includes sidebar, '<a href="../lib/shop/cart_rb.html">Cart</a>'
    assert_includes sidebar, '<a href="../Shop/Cart.html">Cart</a>'
  end

  def test_leads_a_link_in_a_comment_to_a_ruby_file_without_a_listing_to_a_copy_of_it = in_folder do |site, folder|
    write({ "lib/shop.rb" => "# A shop. Try {the cart}[test/cart_test.rb].\nmodule Shop\nend\n" }, site, others: { "test/cart_test.rb" => "puts 1\n" })

    assert_includes File.read(File.join(folder, "Shop.html")), %(<a href="test/cart_test.rb">the cart</a>)
    assert_path_exists File.join(folder, "test/cart_test.rb")
  end

  CROSSING = {
    "README.md" => "# Shop\n\nTry [the cart](examples/cart/app.rb), [its guide](examples/cart/README.md), and [the examples](examples/README.md).\n",
    "doc/guide.md" => "# Guide\n\nSee [the cart's code](../examples/cart/app.rb#source).\n",
    "lib/shop/cart.rb" => "module Shop\n  # A cart.\n  class Cart\n  end\nend\n",
    "examples/README.md" => "# Examples\n\nStart with [the cart](cart/README.md), or go back to [the README](../README.md).\n",
    "examples/cart/README.md" => "# The cart\n\nRead [the guide](../../doc/guide.md), [the class](../../lib/shop/cart.rb), and [the code](app.rb).\n\n![The cart](../../doc/images/cart.png) ![Its icon](icon.png)\n",
    "examples/cart/app.rb" => "# Prints the cart. See {the guide}[link:doc/guide_md.html].\nputs Shop::Cart.new\n",
  }.freeze

  def test_leads_every_link_between_the_docs_and_the_examples_to_a_page_or_file_that_exists = in_folder do |site, _folder|
    notes = write(CROSSING, site, others: { "doc/images/cart.png" => "cart", "examples/cart/icon.png" => "icon" }, sidebar: EXAMPLES)

    assert_empty RDoculous::Pages.new(site, [notes]).broken_links
  end

  def test_leads_a_link_from_an_example_to_a_source_file_to_a_copy_of_it = in_folder do |site, folder|
    write(CROSSING, site, others: { "doc/images/cart.png" => "cart", "examples/cart/icon.png" => "icon" })

    assert_includes File.read(File.join(folder, "examples/cart/README_md.html")), '<a href="../../lib/shop/cart.rb">the class</a>'
    assert_path_exists File.join(folder, "lib/shop/cart.rb")
  end

  def test_links_a_class_s_name_in_an_example_s_comment_to_its_page = in_folder do |site, folder|
    write({ "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n", "examples/cart/app.rb" => "# Prints the cart of Shop.\nputs 1\n" }, site, sidebar: EXAMPLES)

    assert_includes File.read(File.join(folder, "examples/cart/app_rb.html")), '<a href="../../Shop.html"><code>Shop</code></a>'
  end

  def test_publishes_the_files_an_example_shows_at_their_paths_in_the_version = in_folder do |site, folder|
    write(CROSSING, site, others: { "doc/images/cart.png" => "cart", "examples/cart/icon.png" => "icon" })

    assert_equal %w[cart icon], %w[doc/images/cart.png examples/cart/icon.png].map { File.read(File.join(folder, it)) }
  end

  def test_gives_the_readme_in_examples_a_page_and_lists_it_on_the_folder_s_index = in_folder do |site, folder|
    write(CROSSING, site)

    assert_includes File.read(File.join(folder, "examples/index.html")), '<li><a href="README_md.html">Examples</a></li>'
    assert_includes File.read(File.join(folder, "examples/README_md.html")), "Start with"
  end

  def test_writes_no_examples_for_a_version_without_examples = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n", "doc/guide.md" => "# Guide\n" }, site)

    refute_path_exists File.join(folder, "examples")
  end

  def test_says_which_example_rdoc_can_t_parse_after_the_docs = in_folder do |site, _folder|
    err = StringIO.new
    version = Version.new({ "sig/shop.rbs" => "class Shop\n  def a: (\nend\n", "examples/cart/README.md" => "# Cart\n" }, {}, RDoculous::MainPage::DEFAULT)
    switcher = RDoculous::Switcher.new(versions: [version], latest: version, current: version)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:), version:, console: RDoculous::Console.new(out: StringIO.new, err:)).write(site)

    assert_match(%r{\Ardoculous: v1\.2\.3: leaving out sig/shop\.rbs}, err.string)
  end

  def test_shows_the_version_in_the_header_of_a_site_with_one_version = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n" }, site)

    assert_match(%r{class="navbar-brand">\s*Shop v1\.2\.3\s*</a>}, File.read(File.join(folder, "index.html")))
  end

  def test_notes_the_links_and_anchors_of_the_docs_pages_under_the_version_s_folder = in_folder do |site, _folder|
    docs = write({ "README.md" => "# Shop\n\nRead [the guide](doc/guide.md#start).\n", "doc/guide.md" => "# Guide\n\n## Start\n" }, site)

    assert_includes docs.links.map { [it.page, it.href] }, ["v1.2/index.html", "doc/guide_md.html#user-content-start"]
    assert_includes docs.anchors.fetch("v1.2/doc/guide_md.html"), "user-content-start"
  end

  def test_notes_the_links_of_an_example_s_page_with_the_docs = in_folder do |site, _folder|
    notes = write({ "README.md" => "# Shop\n", "examples/cart/README.md" => "# Cart\n\nSee [the shop](../../README.md).\n" }, site)

    assert_includes notes.links.map { [it.page, it.href] }, ["v1.2/examples/cart/README_md.html", "../../index.html"]
  end

  TEMPLATE_IDS = <<~IDS.split.freeze
    toc-nav table-of-contents classindex-section parent-class-section includes-section extends-section sections-section home-section
    sidebar-navigation sidebar-navigation-toggle
    theme-toggle search-results search-field search-surface search-toggle
    icon-list icon-extends icon-includes icon-ancestors icon-instance-methods icon-class-methods icon-layers icon-file icon-chevron
  IDS

  def test_notes_every_id_of_a_class_page_but_the_templates_own = in_folder do |site, folder|
    docs = write({ "lib/shop/cart.rb" => CartSource::RUBY }, site)
    page = RDoculous::HtmlPage::Tag.all(File.read(File.join(folder, "Shop/Cart.html"))).flat_map(&:anchors)

    assert_equal docs.anchors.fetch("v1.2/Shop/Cart.html").sort, (page - TEMPLATE_IDS).sort
  end

  def test_notes_the_headings_in_a_class_s_comment_with_its_ids = in_folder do |site, _folder|
    docs = write({ "lib/shop.rb" => "# The shop.\n#\n# = Prices\nmodule Shop\nend\n" }, site)

    assert_includes docs.anchors.fetch("v1.2/Shop.html"), "module-shop-prices"
  end

  EXAMPLES = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: "Examples", pattern: RDoculous::PathPattern.new(text: "examples/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]))

  CODE = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Code", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: %w[.rb .rbs])))]))

  private def write(files, site, others: {}, style_sheets: [], main_page: nil, sidebar: RDoculous::Sidebar::DEFAULT)
    version = Version.new(files, others, RDoculous::MainPage.new(names: [main_page].compact))
    switcher = RDoculous::Switcher.new(versions: [version], latest: version, current: version)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, style: RDoculous::Theme::Style.new(theme: RDoculous::Theme, sheets: style_sheets), sidebar:), version:).write(site)
  end

  private def with_style_sheet(text)
    Dir.mktmpdir do |folder|
      sheet = File.join(folder, "custom.css")
      File.write(sheet, text)
      yield sheet
    end
  end

  private def in_folder = Dir.mktmpdir { |site| yield site, File.join(site, "v1.2") }
end
