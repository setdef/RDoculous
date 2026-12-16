# frozen_string_literal: true

require_relative "test_helper"

class PageTest < Minitest::Test
  # A file as RDoc parsed it, with only what a page reads of it.
  Parsed = Data.define(:path, :http_url, :full_name, :page_name, :comment) do
    def parse(comment) = RDoc::Markdown.parse(comment)
  end

  def test_is_titled_by_the_first_heading_of_any_level = assert_equal "The <code>guide</code>", page("Intro.\n\n## The `guide`\n\n# Details\n").title

  def test_is_titled_by_the_text_of_a_heading_that_holds_a_link = assert_equal "Using RDoc", page("# Using [RDoc](https://ruby.github.io/rdoc/)\n").title

  def test_is_titled_by_its_file_s_name_without_a_heading = assert_equal "a&amp;b", page("No heading.\n", page_name: "a&b").title

  def test_has_its_title_as_plain_text = assert_equal "The guide <b> & more", page("## The `guide` &lt;b&gt; &amp; *more*\n").plain_title

  def test_reads_a_title_s_html_as_a_browser_does = assert_equal "The guide & more", RDoculous::Page.plain(%(The <span title="a > b">guide</span><!-- <b> --> &amp; more))

  def test_has_its_file_s_name_as_plain_text_without_a_heading = assert_equal "a&b", page("No heading.\n", page_name: "a&b").plain_title

  def test_is_located_at_its_path_but_for_the_main_page = assert_equal "doc/guide_md.html", RDoculous::Page.located(Parsed.new(path: "doc/guide_md.html", http_url: "doc/guide_md.html", full_name: "", page_name: "", comment: ""))

  def test_is_located_at_its_file_s_own_page_as_the_main_page = assert_equal "README_md.html", RDoculous::Page.located(Parsed.new(path: "index.html", http_url: "README_md.html", full_name: "", page_name: "", comment: ""))

  def test_keeps_its_path = assert_equal "doc/tour/start_md.html", page.path

  def test_is_in_the_folders_that_hold_its_file = assert_equal %w[doc tour], page.folders

  def test_is_in_no_folder_at_the_root = assert_equal [], page(full_name: "NOTES.md").folders

  def test_names_the_folder_at_a_depth = assert_equal "tour", page.folder_at(1)

  def test_names_no_folder_below_its_own = assert_nil page.folder_at(2)

  def test_keeps_the_path_of_its_file_s_page_for_the_main_page = assert_equal "README_md.html", page(path: "index.html", http_url: "README_md.html", full_name: "README.md").path

  private def page(markdown = "# Start here\n", path: "doc/tour/start_md.html", http_url: path, full_name: "doc/tour/start.md", page_name: "start") =
    RDoculous::Page.of(Parsed.new(path:, http_url:, full_name:, page_name:, comment: markdown))
end
