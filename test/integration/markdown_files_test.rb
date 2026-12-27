# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"

class MarkdownFilesTest < Minitest::Test
  Version = Data.define(:files, :others, :hosting) do
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def documented = files
    def supplies = RDoculous::Supplies::NONE
    def folder = RDoculous::SiteFolder.new(["v1.2"])
    def label = "v1.2.3"
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.merge(others).slice(*paths)
    def publishable = RDoculous::PublishableFiles.new(listed: [*files, *others].map(&:first), sources: RDoculous::Sources::DEFAULT)
    def summary = nil
    def released? = true
  end

  FILES = {
    "README.md" => "# Shop\n\nRead [the guide](doc/guide.md#start), and see Shop.\n",
    "doc/guide.md" => "# The guide\n\n## Start\n\nBack to [the README](../README.md).\n",
    "doc/notes.rdoc" => "= Notes\n\nSee {the guide}[rdoc-ref:doc/guide.md].\n",
    "doc/cart/app.rb" => "# Prints *the* cart.\nputs 1\n",
    "lib/shop.rb" => "# The shop. See {the README}[rdoc-ref:README.md].\nmodule Shop\nend\n",
  }.freeze

  HOSTING = RDoculous::Hosting.new(root: "https://github.com/shop/shop/blob", ref: "v1.2.3", prefix: "")

  SIDEBAR = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Pages", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]))

  def setup = @site = Dir.mktmpdir("rdoculous-markdown-files-test-")

  def teardown = FileUtils.rm_rf(@site)

  def test_starts_with_the_version_and_a_way_to_the_first_page = assert_equal ["[Shop v1.2.3 documentation](index.md)", "[Shop v1.2.3 documentation](../index.md)", "[Shop v1.2.3 documentation](../../index.md)"], build.then { %w[index.md doc/guide_md.md doc/cart/index.md].map { read(it).lines(chomp: true).first } }

  def test_leads_a_link_to_a_page_to_its_markdown_file = build.then { assert_includes read("index.md"), "Read [the guide](doc/guide_md.md#start), and see Shop.\n" }

  def test_has_the_main_page_at_its_file_s_path_too = build.then { assert_includes read("README_md.md"), "Read [the guide](doc/guide_md.md#start)" }

  def test_leads_a_link_to_the_main_page_to_the_first_page_s_markdown_file = build.then { assert_includes read("doc/guide_md.md"), "Back to [the README](../index.md).\n" }

  def test_writes_an_rdoc_page = build.then { assert_equal "# Notes\n\nSee [the guide](guide_md.md).\n", read("doc/notes_rdoc.md").partition("\n\n").last }

  def test_writes_a_source_file_s_page = build.then { assert_equal "# `app.rb`\n\nPrints **the** cart.\n\n## Source\n\n```ruby\n# Prints *the* cart.\nputs 1\n```\n", read("doc/cart/app_rb.md").partition("\n\n").last }

  def test_writes_a_folder_s_index = build.then { assert_equal "# doc\n\n- [The guide](guide_md.md)\n- [Notes](notes_rdoc.md)\n- [cart/](cart/index.md)\n", read("doc/index.md").partition("\n\n").last }

  def test_writes_a_class_s_page = build.then { assert_equal "# module Shop\n\n## Description\n\nThe shop. See [the README](index.md).\n\n## Definition\n\nDefined in: `lib/shop.rb`\n", read("Shop.md").partition("\n\n").last }

  def test_leads_each_page_made_from_a_file_to_that_file
    build(hosting: HOSTING)

    assert_equal(
      { "README_md.md" => "README.md", "doc/cart/app_rb.md" => "doc/cart/app.rb", "doc/guide_md.md" => "doc/guide.md", "doc/notes_rdoc.md" => "doc/notes.rdoc", "index.md" => "README.md", "lib/shop_rb.md" => "lib/shop.rb" },
      markdown_files.to_h { [it, read(it).lines(chomp: true)[2][%r{\ASource: \[`(.*)`\]\(https://github\.com/shop/shop/blob/v1\.2\.3/\1\)\z}, 1]] }.compact.sort.to_h
    )
  end

  def test_leads_a_method_to_its_lines = build({ "lib/shop.rb" => "module Shop\n  # Opens.\n  def self.open\n    1\n  end\nend\n" }, hosting: HOSTING).then { assert_includes read("Shop.md"), "Opens.\n\nSource: [`lib/shop.rb:3-5`](https://github.com/shop/shop/blob/v1.2.3/lib/shop.rb#L3-L5)\n" }

  def test_says_what_the_docs_are_of_without_a_main_page = build({ "lib/shop.rb" => "module Shop\nend\n" }).then { assert_equal "This is the API documentation for Shop v1.2.3.\n", read("index.md").partition("\n\n").last }

  def test_leads_every_link_to_a_file_that_the_build_wrote
    build
    links = markdown_files.flat_map { |file| Commonmarker.parse(read(file)).walk.select { it.type == :link }.map { RDoculous::Url.new(text: it.url, page: file).target } }

    refute_empty links
    assert_empty links.reject { File.file?(path(it)) }
  end

  THEMES = [RDoculous::Theme, RDoculous::Theme::Folio, RDoculous::Theme::Kumiko].freeze

  def test_leads_each_page_in_every_theme_to_its_markdown_file = THEMES.each do |theme|
    build(theme:)

    refute_empty pages
    pages.each do |page|
      assert_equal ["#{File.basename(page, '.html')}.md"], alternates(page), "#{theme}: #{page}"
      assert_path_exists path(page.sub(/html\z/, "md"))
    end
  end

  def test_leads_a_page_to_its_markdown_file_from_its_head = THEMES.each { |theme| build(theme:).then { assert_operator read("Shop.html").index('rel="alternate"'), :<, read("Shop.html").index("<body"), theme } }

  # A page has the actions in each of these places, and its style sheet shows
  # those that the window has room for.
  PLACES = %w[first column].freeze

  PLACES_OF_A_CLASS = { RDoculous::Theme => %w[first column], RDoculous::Theme::Folio => %w[first column last], RDoculous::Theme::Kumiko => %w[column last] }.freeze

  def test_offers_the_markdown_file_of_each_page_in_every_theme = THEMES.each do |theme|
    build(theme:)

    assert_equal PLACES_OF_A_CLASS.fetch(theme).product(["Shop.md"]), offers("Shop.html"), theme
    (pages - ["Shop.html"]).each { |page| assert_equal PLACES.product(["#{File.basename(page, '.html')}.md"]), offers(page), "#{theme}: #{page}" }
  end

  def test_offers_a_page_s_markdown_file_right_under_its_title = THEMES.each do |theme|
    build(theme:)

    %w[index.html README_md.html doc/guide_md.html doc/notes_rdoc.html doc/cart/app_rb.html doc/cart/index.html].each { assert_match %r{</h1>\s*<div class="rdoculous-actions rdoculous-actions-first">}, read(it), "#{theme}: #{it}" }
  end

  def test_offers_the_markdown_file_of_docs_without_a_main_page_before_their_text = THEMES.each do |theme|
    build({ "lib/shop.rb" => "module Shop\nend\n" }, theme:)

    assert_equal PLACES.product(["index.md"]), offers("index.html"), theme
    assert_operator read("index.html").index("rdoculous-actions-first"), :<, read("index.html").index("This is the API documentation"), theme
    assert_equal PLACES_OF_A_CLASS.fetch(theme).product(["Shop.md"]), offers("Shop.html"), theme
  end

  def test_offers_a_class_s_markdown_file_in_the_default_theme_before_its_description = build.then { assert_match %r{<section class="description">\s*<div class="rdoculous-actions rdoculous-actions-first">.*?</div>\s*<p>The shop.}m, read("Shop.html") }

  def test_leaves_the_links_to_markdown_files_out_of_the_link_check = build.then { assert_empty @notes.links.map(&:href).grep(/_md\.md|Shop\.md|index\.md/) }

  def test_escapes_the_name_of_a_markdown_file_in_a_url = build({ "doc/50% off & more.md" => "# Sale\n" }).then { assert_equal ["50%25%20off%20%26%20more_md.md"], alternates("doc/50% off & more_md.html") }

  def test_leads_a_page_of_any_kind_without_a_markdown_file_to_none
    taken = %w[Shop.md README_md.md doc/guide_md.md examples/index.md index.md]
    links = taken.map { "[It](#{it})" }.join(" ")
    build(FILES.merge("README.md" => "# Shop\n\n#{links}\n", "examples/app.rb" => "puts 1\n"), others: taken.to_h { [it, "The project's.\n"] })

    assert_equal taken.map { it.sub(/md\z/, "html") }.sort, pages.select { alternates(it).empty? }
    assert_equal pages.select { alternates(it).empty? }, pages.reject { read(it).include?("rdoculous-a") }
  end

  TAKEN = { "README.md" => "# Shop\n\nSee [the index](examples/index.md).\n", "examples/app.rb" => "puts 1\n" }.freeze

  def test_keeps_a_file_of_the_project_s_at_a_page_s_markdown_path_and_says_so = assert_equal(
    ["rdoculous: v1.2.3: leaving out the Markdown file of examples/index.html, since the project's file examples/index.md has its path\n", "# The project's\n"],
    [build(TAKEN, others: { "examples/index.md" => "# The project's\n" }), read("examples/index.md")]
  )

  def test_writes_a_page_s_markdown_file_when_the_version_lacks_the_file_a_link_names = build(TAKEN).then { assert_includes read("examples/index.md"), "# examples\n" }

  private def build(files = FILES, others: {}, theme: RDoculous::Theme, hosting: RDoculous::NoHosting::NONE)
    FileUtils.rm_rf(path("."))
    err = StringIO.new
    version = Version.new(files, others, hosting)
    switcher = RDoculous::Switcher.new(versions: [version], latest: version, current: version)
    @notes = RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, sidebar: SIDEBAR, style: RDoculous::Theme::Style.new(theme:, sheets: [])), version:, console: RDoculous::Console.new(out: StringIO.new, err:)).write(@site)
    err.string
  end

  private def pages = Dir.glob("**/*.html", base: File.join(@site, "v1.2")).sort

  private def alternates(page) = read(page).scan(%r{<link rel="alternate" type="text/markdown" href="([^"]*)">}).flatten

  private def offers(page) = read(page).scan(%r{<div class="rdoculous-actions rdoculous-actions-(\w+)">.*?<a href="([^"]*)" type="text/markdown">}m)

  private def markdown_files = Dir.glob("**/*.md", base: File.join(@site, "v1.2"))

  private def path(file) = File.join(@site, "v1.2", file)

  private def read(file) = File.read(path(file))
end
