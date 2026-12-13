# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class DocsTest < Minitest::Test
  DOCS = Parts.docs

  def test_is_labeled_as_its_version_is = assert_equal "v1.0", DOCS.label

  def test_takes_its_version_s_main_page = assert_same RDoculous::MainPage::DEFAULT, DOCS.main_page

  def test_renders_no_examples = assert_same false, DOCS.examples?

  def test_leads_a_link_to_a_source_file_to_its_own_class_pages = assert_nil DOCS.class_pages
end
