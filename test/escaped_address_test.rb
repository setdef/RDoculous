# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class EscapedAddressTest < Minitest::Test
  def test_leads_to_a_file_s_page_whatever_it_is_called = assert_equal "../docs/ready%3F%20%231_md.html", file("docs/ready? #1.md").as_href("Shop/Cart.html")

  def test_leaves_a_name_that_needs_no_escape_as_it_is = assert_equal "guide_md.html", file("docs/guide.md").as_href("docs/tour_md.html")

  private def file(path) = RDoc::Store.new(RDoc::Options.new.tap { it.place(Parts.docs) }).add_file(path)
end
