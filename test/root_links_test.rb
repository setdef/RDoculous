# frozen_string_literal: true

require_relative "test_helper"

class RootLinksTest < Minitest::Test
  def test_leads_an_image_from_the_root_of_the_version = assert_includes render("doc/guide_md.html", "![A chart](/doc/images/chart.png)"), 'src="images/chart.png"'

  def test_leads_an_image_in_rdoc_s_markup_from_the_root_of_the_version = assert_includes render("examples/chart/app_rb.html", "rdoc-image:/doc/images/chart.png", markup: :rdoc), 'src="../../doc/images/chart.png"'

  def test_keeps_the_alt_text_of_an_image_from_the_root = assert_includes render("doc/guide_md.html", "![A chart: sales](/doc/chart.png)"), 'src="chart.png" alt="A chart: sales"'

  def test_leads_a_link_from_the_root_of_the_version = assert_includes render("doc/guide_md.html", "[the data](/data/prices.csv)"), 'href="../data/prices.csv"'

  def test_sends_a_link_from_the_root_to_a_page_of_rdoc = assert_includes render("doc/guide_md.html", "[the tour](/doc/tour.md#start)"), 'href="tour_md.html#start"'

  def test_leads_from_the_root_to_the_main_page = assert_includes render("doc/guide_md.html", "[the README](/README.md)", main_page: "README.md"), 'href="../index.html"'

  def test_keeps_the_query_and_the_fragment = assert_includes render("doc/guide_md.html", "[the data](/data/a.csv?raw=1#top)"), 'href="../data/a.csv?raw=1#top"'

  def test_leads_a_link_from_the_main_page_to_a_file_in_its_folder = assert_includes render("index.html", "[the data](/a.csv)"), 'href="a.csv"'

  def test_notes_the_file_a_root_image_shows = assert_equal %w[doc/images/chart.png], noted("examples/chart/app_rb.html", "![A chart](/doc/images/chart.png)")

  def test_leaves_a_link_without_a_path_to_the_server = assert_includes render("doc/guide_md.html", "[the site](/#top)"), 'href="/#top"'

  def test_leaves_a_link_to_another_host_to_the_server = assert_includes render("doc/guide_md.html", "[the web](//example.com/a)"), 'href="//example.com/a"'

  def test_leaves_a_link_relative_to_its_page_as_it_was = assert_includes render("doc/guide_md.html", "[the data](data.csv)"), 'href="data.csv"'

  private def render(from_path, text, markup: :markdown, main_page: nil) = convert(from_path, text, markup:, main_page:).first

  private def noted(from_path, text) = convert(from_path, text, markup: :markdown, main_page: nil).last.to_a

  private def convert(from_path, text, markup:, main_page:)
    options = RDoc::Options.new
    options.main_page = main_page
    store = RDoc::Store.new(options)
    document = (markup == :markdown) ? RDoc::Markdown.parse(text) : RDoc::Markup.parse(text)
    [RDoc::Markup::ToHtmlCrossref.new(from_path, store.add_file("doc/guide.md")).convert(document), store.linked_files]
  end
end
