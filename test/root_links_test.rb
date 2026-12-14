# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class RootLinksTest < Minitest::Test
  def test_leads_an_image_from_the_root_of_the_version = assert_includes render("doc/guide_md.html", "![A chart](/doc/images/chart.png)"), 'src="images/chart.png"'

  def test_leads_an_image_in_rdoc_s_markup_from_the_root_of_the_version = assert_includes render("examples/chart/app_rb.html", "rdoc-image:/doc/images/chart.png", markup: :rdoc), 'src="../../doc/images/chart.png"'

  def test_keeps_the_alt_text_of_an_image_from_the_root = assert_includes render("doc/guide_md.html", "![sales](/doc/chart.png)"), 'src="chart.png" alt="sales"'

  def test_leads_a_link_from_the_root_of_the_version = assert_includes render("doc/guide_md.html", "[the data](/data/prices.csv)"), 'href="../data/prices.csv"'

  def test_sends_a_link_from_the_root_to_a_page_of_rdoc = assert_includes render("doc/guide_md.html", "[the tour](/doc/tour.md#start)"), 'href="tour_md.html#start"'

  def test_leads_from_the_root_to_the_main_page = assert_includes render("doc/guide_md.html", "[the README](/README.md)", main_page: "README.md"), 'href="../index.html"'

  def test_keeps_the_query_and_the_fragment = assert_includes render("doc/guide_md.html", "[the data](/data/a.csv?raw=1#top)"), 'href="../data/a.csv?raw=1#top"'

  def test_leads_a_link_from_the_main_page_to_a_file_in_its_folder = assert_includes render("index.html", "[the data](/a.csv)"), 'href="a.csv"'

  def test_leads_a_link_in_a_main_page_in_a_folder_from_the_file_s_folder = assert_includes render("index.html", "[the guide](guide.md#a)", file: "profile/README.md"), 'href="profile/guide_md.html#a"'

  def test_leads_an_image_in_a_main_page_in_a_folder_from_the_file_s_folder = assert_includes render("index.html", "![A logo](images/logo.png)", file: "profile/README.md"), 'src="profile/images/logo.png"'

  def test_leads_an_image_in_rdoc_s_markup_in_a_main_page_in_a_folder_from_the_file_s_folder = assert_includes render("index.html", "rdoc-image:images/logo.png", markup: :rdoc, file: "profile/README.md"), 'src="profile/images/logo.png"'

  def test_leads_a_link_in_a_main_page_in_a_folder_out_of_its_folder_through_the_folder = assert_includes render("index.html", "[the license](../LICENSE.txt)", file: "profile/README.md"), 'href="profile/../LICENSE.txt"'

  def test_notes_the_file_an_image_in_a_main_page_in_a_folder_shows = assert_equal %w[profile/images/logo.png], noted("index.html", "![A logo](images/logo.png)", file: "profile/README.md")

  def test_sends_a_link_from_a_main_page_in_a_folder_to_itself_to_the_index = assert_includes render("index.html", "[top](README.md#x)", file: "profile/README.md", main_page: "profile/README.md"), 'href="index.html#x"'

  def test_leaves_a_link_in_the_page_of_a_file_in_a_folder_as_it_leads_from_the_page = assert_includes render("profile/README_md.html", "![A logo](images/logo.png)", file: "profile/README.md"), 'src="images/logo.png"'

  def test_notes_the_file_a_root_image_shows = assert_equal %w[doc/images/chart.png], noted("examples/chart/app_rb.html", "![A chart](/doc/images/chart.png)")

  def test_leaves_a_link_without_a_path_to_the_server = assert_includes render("doc/guide_md.html", "[the site](/#top)"), 'href="/#top"'

  def test_leaves_a_link_to_another_host_to_the_server = assert_includes render("doc/guide_md.html", "[the web](//example.com/a)"), 'href="//example.com/a"'

  def test_leads_a_link_from_the_root_of_the_version_on_a_page_of_a_run_in_a_folder_of_it = assert_includes(
    render("cart/app_rb.html", "![A chart](/doc/images/chart.png)", file: "cart/app.rb", part: Parts.placed), 'src="../../doc/images/chart.png"'
  )

  def test_leaves_a_link_relative_to_its_page_as_it_was = assert_includes render("doc/guide_md.html", "[the data](data.csv)"), 'href="data.csv"'

  private def render(from_path, text, markup: :markdown, main_page: nil, file: "doc/guide.md", part: nil) = convert(from_path, text, markup:, main_page:, file:, part:).first

  private def noted(from_path, text, file: "doc/guide.md") = convert(from_path, text, markup: :markdown, main_page: nil, file:, part: nil).last.to_a

  private def convert(from_path, text, markup:, main_page:, file:, part:)
    options = RDoc::Options.new
    options.main_page = main_page
    store = RDoc::Store.new(options)
    store.options.place(part) if part
    document = (markup == :markdown) ? RDoc::Markdown.parse(text) : RDoc::Markup.parse(text)
    [RDoc::Markup::ToHtmlCrossref.new(from_path, store.add_file(file)).convert(document), store.linked_files]
  end
end
