# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class LlmsTxtSiteTest < Minitest::Test
  FILES = {
    "README.md" => "# The shop\n\nRead [the guide](docs/guide.md).\n",
    "AGENTS.md" => "# Agents\n",
    "docs/guide.md" => "# The `guide` & more\n",
    "docs/how-to/pay.md" => "# Pay\n",
    "docs/how-to/50% off.md" => "# Save\n",
    "docs/tour.md" => "# The tour\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\n  # A cart.\n  class Cart\n  end\n\n  # Another name.\n  Basket = Cart\nend\n\n# Another shop.\nmodule Shop2\nend\n",
    "shop.gemspec" => %(Gem::Specification.new { |spec| spec.summary = "Sells tea." }\n),
  }.freeze

  SETTINGS = <<~KDL
    name "Shop"
    hide "AGENTS.md"
    section "Guides" path="docs/**" {
        group "First steps" path="tour.md"
    }
  KDL

  PAGES = <<~MARKDOWN
    ## Guides

    - [The tour](docs/tour_md.md)
    - [The guide & more](docs/guide_md.md)
    - [Save](docs/how-to/50%25%20off_md.md)
    - [Pay](docs/how-to/pay_md.md)

    ## Pages

    - [The shop](README_md.md)

    ## Classes and Modules

    - [Shop](Shop.md)
    - [Shop::Cart](Shop/Cart.md)
    - [Shop2](Shop2.md)
  MARKDOWN

  VERSIONS = "## Latest version\n\n- [v1.1.0](v1.1/llms.txt)\n\n## Other versions\n\n- [trunk](trunk/llms.txt)\n- [v1.0.0](v1.0/llms.txt)\n"

  def setup = @public = File.join(@folder = Dir.mktmpdir("rdoculous-llms-txt-test-"), "public")

  def teardown = FileUtils.rm_rf(@folder)

  def test_lists_a_version_s_pages_as_its_sidebar_does_then_its_classes = build.then { assert_equal "# Shop v1.1.0\n\n> Sells tea.\n\n#{PAGES}", read("v1.1/llms.txt") }

  def test_has_the_order_of_the_sidebar_of_every_theme = %w[aliki folio kumiko].each do |theme|
    build("theme #{theme}\n")
    sidebar = read("v1.1/docs/tour_md.html")[%r{<nav[^>]*(?:sidebar-navigation|index).*?</nav>}m].to_s.scan(/href="([^"#]+\.html)"/).flatten.uniq

    refute_empty sidebar
    assert_equal sidebar.map { Pathname("docs").join(it).to_s.sub(/html\z/, "md") }, links("v1.1/llms.txt").map { RDoculous::PercentEscapes.read(it) }, theme
  end

  def test_covers_each_version_in_its_folder = build.then { assert_equal ["# Shop trunk", "# Shop v1.1.0", "# Shop v1.0.0", "# Shop v1.1.0"], %w[trunk v1.1 v1.0 latest].map { read("#{it}/llms.txt").lines(chomp: true).first } }

  def test_leads_from_the_front_page_s_folder_to_each_version_s_the_latest_first = build.then { assert_equal "# Shop\n\n> Sells tea.\n\n#{VERSIONS}", read("llms.txt") }

  def test_covers_trunk_at_the_root_and_leads_to_the_other_versions = build("root trunk\n").then { assert_equal "# Shop trunk\n\n> Sells tea.\n\n#{PAGES}\n#{VERSIONS.sub("- [trunk](trunk/llms.txt)\n", '')}", read("llms.txt") }

  def test_covers_the_latest_release_at_the_root_and_leads_to_the_other_versions = build("root latest\n").then { assert_equal "# Shop v1.1.0\n\n> Sells tea.\n\n#{PAGES}\n#{VERSIONS[/## Other.*/m]}", read("llms.txt") }

  def test_leads_every_link_to_a_file_that_the_build_wrote = ["", "root trunk\n", "root latest\n", "versions latest\n", "theme folio\n"].each do |settings|
    build(settings)
    targets = Dir.glob("**/llms.txt", base: @public).flat_map { |file| links(file).map { RDoculous::Url.new(text: it, page: file).target } }

    refute_empty targets
    assert_empty targets.reject { File.file?(File.join(@public, it)) }, settings
  end

  def test_covers_every_page_that_leads_to_it = ["", "root trunk\n", "root latest\n", "theme folio\n", "theme kumiko\n"].each do |settings|
    build(settings)
    pages = Dir.glob("**/*.html", base: @public)

    refute_empty pages
    pages.each { |page| assert_equal [RDoculous::SiteFolder.new(version(page)).join("llms.txt")], describers(page), "#{settings}: #{page}" }
  end

  # RDoc would otherwise choose the file, and give it a page.
  WITHOUT_IT = { ".document" => "README.md docs lib\n" }.freeze

  def test_leads_to_a_page_whose_markdown_file_gives_way_to_a_file_of_the_project_s
    build(files: FILES.merge("docs/tour.md" => "# The tour\n\n[It](../Shop/Cart.md)\n", "Shop/Cart.md" => "The project's.\n", **WITHOUT_IT))

    assert_equal "The project's.\n", read("trunk/Shop/Cart.md")
    assert_includes read("trunk/llms.txt"), "- [Shop::Cart](Shop/Cart.html)\n"
  end

  def test_keeps_a_file_of_the_project_s_that_a_page_links_to
    build(files: FILES.merge("docs/tour.md" => "# The tour\n\n[It](../llms.txt)\n", "llms.txt" => "The project's.\n", **WITHOUT_IT))

    assert_equal ["The project's.\n", "# Shop\n"], [read("trunk/llms.txt"), read("llms.txt").lines.first]
  end

  def test_takes_the_place_of_a_file_of_the_project_s_that_no_page_links_to = build(files: FILES.merge("llms.txt" => "The project's.\n")).then { assert_equal "# Shop trunk\n", read("trunk/llms.txt").lines.first }

  private def build(settings = "", files: FILES)
    FileUtils.rm_rf(@public)
    repository = Repository.new.write(files.merge(RDoculous::SettingsFile::PATH => SETTINGS + settings)).commit(tag: "v1.0.0").commit(tag: "v1.1.0")
    RDoculous::Site.new(project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)), output: @public, console: RDoculous::NoConsole::NONE).build
  ensure
    repository&.delete
  end

  private def links(file) = Commonmarker.parse(read(file)).walk.select { it.type == :link }.map(&:url)

  private def version(page) = page.split("/").first(1) & %w[trunk v1.0 v1.1 latest]

  private def describers(page) = read(page)[/<head>.*?<body/m].scan(/<link rel="describedby" href="([^"]*)">/).flatten.map { RDoculous::Url.new(text: it, page:).target }

  private def read(file) = File.read(File.join(@public, file))
end
