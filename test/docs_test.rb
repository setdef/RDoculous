# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/parts"

class DocsTest < Minitest::Test
  DOCS = Parts.docs

  def test_is_labeled_as_its_version_is = assert_equal "v1.0", DOCS.label

  def test_takes_its_version_s_main_page = assert_same RDoculous::MainPage::DEFAULT, DOCS.main_page

  def test_gives_no_file_a_listing_without_file_types_in_its_sections = assert_equal false, DOCS.listing?("demos/cart.rb")

  def test_gives_a_ruby_example_no_listing_without_its_type_in_its_section = assert_equal false, DOCS.listing?("examples/cart/app.rb")

  def test_gives_a_ruby_example_a_listing_with_its_type_in_its_section = assert Parts.examples.listing?("examples/cart/app.rb")

  def test_leaves_a_markdown_example_to_rdoc = assert_equal false, DOCS.listing?("examples/cart/README.md")
end
