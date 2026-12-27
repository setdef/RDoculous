# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class EscapedAddressTest < Minitest::Test
  def test_leads_to_a_file_s_page_whatever_it_is_called = assert_equal "../docs/ready%3F%20%231_md.html", file("docs/ready? #1.md").as_href("Shop/Cart.html")

  def test_leaves_a_name_that_needs_no_escape_as_it_is = assert_equal "guide_md.html", file("docs/guide.md").as_href("docs/tour_md.html")

  def test_gives_a_file_s_page_its_canonical_address_whatever_it_is_called = assert_equal "https://example.com/a%20b/trunk/docs/%22100%25%22%3F%20%231_md.html", file('docs/"100%"? #1.md', "https://example.com/a%20b/trunk/").canonical_url

  def test_gives_a_file_s_page_no_canonical_address_without_a_root = assert_nil file("docs/guide.md").canonical_url

  private def file(path, canonical_root = nil)
    options = RDoc::Options.new.tap { it.place(Parts.docs) }
    options.canonical_root = canonical_root
    RDoc::Store.new(options).add_file(path)
  end
end
