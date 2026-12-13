# frozen_string_literal: true

require_relative "test_helper"

class DocsTest < Minitest::Test
  DOCS = RDoculous::Docs.new(label: "v1.0.0", files: {}, main_page: RDoculous::MainPage::DEFAULT, navigation: nil, sections: RDoculous::Sections::DEFAULT)

  def test_renders_no_examples = assert_same false, DOCS.examples?

  def test_leads_a_link_to_a_source_file_to_its_own_class_pages = assert_nil DOCS.class_pages
end
