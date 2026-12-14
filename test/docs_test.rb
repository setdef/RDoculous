# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class DocsTest < Minitest::Test
  DOCS = Parts.docs

  def test_is_labeled_as_its_version_is = assert_equal "v1.0", DOCS.label

  def test_takes_its_version_s_main_page = assert_same RDoculous::MainPage::DEFAULT, DOCS.main_page

  def test_leads_a_link_to_a_source_file_to_its_own_class_pages = assert_nil DOCS.class_pages

  def test_gives_no_file_a_listing_without_file_types_in_its_sections = assert_equal false, DOCS.listing?("demos/cart.rb")

  def test_gives_a_ruby_example_a_listing_whatever_its_sections_say = assert DOCS.listing?("examples/cart/app.rb")

  def test_leaves_a_markdown_example_to_rdoc = assert_equal false, DOCS.listing?("examples/cart/README.md")
end
