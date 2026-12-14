# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class PageUrlTest < Minitest::Test
  def test_leads_a_path_from_the_root_from_the_page = assert_equal "../data/a.csv?raw=1#top", url("/data/a.csv?raw=1#top", "doc/guide_md.html").from_page

  def test_leads_a_path_from_the_root_from_the_page_s_path_in_the_version = assert_equal "../../doc/a.png", url("/doc/a.png", "cart/app_rb.html", part: Parts.placed).from_page

  def test_leads_a_relative_path_on_the_main_page_from_its_file_s_folder = assert_equal "profile/images/logo.png", url("images/logo.png", "index.html", "profile/README.md").from_page

  def test_leaves_a_relative_path_on_the_main_page_at_the_root_as_it_is = assert_equal "images/logo.png", url("images/logo.png", "index.html", "README.md").from_page

  def test_leaves_a_relative_path_on_another_page_as_it_is = assert_equal "./images/logo.png", url("./images/logo.png", "profile/README_md.html", "profile/README.md").from_page

  def test_places_the_page_in_the_version = assert_equal "examples/cart/app_rb.html", url("a.png", "cart/app_rb.html", part: Parts.placed).page

  private def url(text, path, file = "doc/guide.md", part: nil)
    store = RDoc::Store.new(RDoc::Options.new)
    store.options.place(part) if part
    RDoculous::PageUrl.new(text:, path:, file: store.add_file(file))
  end
end
