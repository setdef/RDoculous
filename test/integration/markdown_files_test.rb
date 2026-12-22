# frozen_string_literal: true

require "stringio"
require_relative "../test_helper"

# The Markdown file beside each page of a version's docs.
class MarkdownFilesTest < Minitest::Test
  # A version whose docs are built from +files+, and which has +others+ too.
  Version = Data.define(:files, :others) do
    def folder = RDoculous::SiteFolder.new(["v1.2"])
    def label = "v1.2.3"
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.merge(others).slice(*paths)
  end

  FILES = {
    "README.md" => "# Shop\n\nRead [the guide](doc/guide.md#start), and see Shop.\n",
    "doc/guide.md" => "# The guide\n\n## Start\n\nBack to [the README](../README.md).\n",
    "doc/notes.rdoc" => "= Notes\n\nSee {the guide}[rdoc-ref:doc/guide.md].\n",
    "doc/cart/app.rb" => "# Prints *the* cart.\nputs 1\n",
    "lib/shop.rb" => "# The shop. See {the README}[rdoc-ref:README.md].\nmodule Shop\nend\n",
  }.freeze

  # The sidebar of section "Pages" with-files="rb", over every file.
  SIDEBAR = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Pages", file_types: RDoculous::FileTypes::RUBY)]))

  def setup = @site = Dir.mktmpdir("rdoculous-markdown-files-test-")

  def teardown = FileUtils.rm_rf(@site)

  def test_starts_with_the_version_and_a_way_to_the_first_page = assert_equal ["[Shop v1.2.3 documentation](index.md)", "[Shop v1.2.3 documentation](../index.md)", "[Shop v1.2.3 documentation](../../index.md)"], build.then { %w[index.md doc/guide_md.md doc/cart/index.md].map { read(it).lines(chomp: true).first } }

  def test_leads_a_link_to_a_page_to_its_markdown_file = build.then { assert_includes read("index.md"), "Read [the guide](doc/guide_md.md#start), and see Shop.\n" }

  def test_has_the_main_page_at_its_file_s_path_too = build.then { assert_includes read("README_md.md"), "Read [the guide](doc/guide_md.md#start)" }

  def test_leads_a_link_to_the_main_page_to_the_first_page_s_markdown_file = build.then { assert_includes read("doc/guide_md.md"), "Back to [the README](../index.md).\n" }

  def test_writes_an_rdoc_page = build.then { assert_equal "# Notes\n\nSee [the guide](guide_md.md).\n", read("doc/notes_rdoc.md").partition("\n\n").last }

  def test_writes_a_source_file_s_page = build.then { assert_equal "# `app.rb`\n\nPrints **the** cart.\n\n## Source\n\n```ruby\n# Prints *the* cart.\nputs 1\n```\n", read("doc/cart/app_rb.md").partition("\n\n").last }

  def test_writes_a_folder_s_index = build.then { assert_equal "# doc\n\n- [The guide](guide_md.md)\n- [Notes](notes_rdoc.md)\n- [cart/](cart/index.md)\n", read("doc/index.md").partition("\n\n").last }

  def test_says_what_the_docs_are_of_without_a_main_page = build({ "lib/shop.rb" => "module Shop\nend\n" }).then { assert_equal "This is the API documentation for Shop v1.2.3.\n", read("index.md").partition("\n\n").last }

  def test_leads_every_link_to_a_file_that_the_build_wrote
    build
    links = markdown_files.flat_map { |file| Commonmarker.parse(read(file)).walk.select { it.type == :link }.map { RDoculous::Url.new(text: it.url, page: file).target } }

    refute_empty links
    assert_empty links.reject { File.file?(path(it)) }
  end

  # The folder examples/ gets an index of its pages at examples/index.html,
  # and the README links to a file of the project's at examples/index.md.
  TAKEN = { "README.md" => "# Shop\n\nSee [the index](examples/index.md).\n", "examples/app.rb" => "puts 1\n" }.freeze

  def test_keeps_a_file_of_the_project_s_at_a_page_s_markdown_path_and_says_so = assert_equal(
    ["rdoculous: v1.2.3: leaving out the Markdown file of examples/index.html, since the project's file examples/index.md has its path\n", "# The project's\n"],
    [build(TAKEN, others: { "examples/index.md" => "# The project's\n" }), read("examples/index.md")]
  )

  def test_writes_a_page_s_markdown_file_when_the_version_lacks_the_file_a_link_names = build(TAKEN).then { assert_includes read("examples/index.md"), "# examples\n" }

  private def build(files = FILES, others: {})
    err = StringIO.new
    version = Version.new(files, others)
    switcher = RDoculous::Switcher.new(versions: [version], latest: version, current: version)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(name: "Shop", switcher:, sidebar: SIDEBAR), version:, err:).write(@site)
    err.string
  end

  private def markdown_files = Dir.glob("**/*.md", base: File.join(@site, "v1.2"))

  private def path(file) = File.join(@site, "v1.2", file)

  private def read(file) = File.read(path(file))
end
