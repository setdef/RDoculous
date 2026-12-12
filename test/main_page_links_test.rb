# frozen_string_literal: true

require_relative "test_helper"

class MainPageLinksTest < Minitest::Test
  def test_sends_a_link_to_the_main_page_to_the_index = assert_includes link("doc/guide_md.html", "../README.md"), 'href="../index.html"'

  def test_keeps_the_fragment_of_a_link_to_the_main_page = assert_includes link("doc/guides/start_md.html", "../../README.md#install"), 'href="../../index.html#install"'

  def test_sends_a_link_from_the_main_page_to_itself_to_the_index = assert_includes link("index.html", "README.md#usage", file: "README.md"), 'href="index.html#usage"'

  def test_leaves_a_link_to_another_page_to_rdoc = assert_includes link("doc/guide_md.html", "other.md"), 'href="other_md.html"'

  def test_leaves_a_link_to_a_file_of_the_main_page_s_name_in_another_folder_to_rdoc = assert_includes link("doc/guide_md.html", "README.md"), 'href="README_md.html"'

  def test_leaves_a_link_to_the_main_page_s_file_to_rdoc_when_there_is_no_main_page = assert_includes link("doc/guide_md.html", "../README.md", main_page: nil), 'href="../README_md.html"'

  def test_keeps_the_label_of_a_link_to_the_main_page = assert_includes link("doc/guide_md.html", "../README.md"), ">the README</a>"

  private def link(from_path, url, main_page: "README.md", file: "doc/guide.md")
    options = RDoc::Options.new
    options.main_page = main_page
    page = RDoc::Store.new(options).add_file(file)
    RDoc::Markup::ToHtmlCrossref.new(from_path, page).convert(RDoc::Markdown.parse("[the README](#{url})"))
  end
end
