# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class RDocLinkTest < Minitest::Test
  def test_leads_to_a_ruby_rdoc_or_markdown_file_without_a_page_from_the_root_as_written = assert_equal ["link:test/cart%20test.rb?plain=1#L3", "link:doc/faq.rdoc", "link:tour.MD"], %w[../test/cart%20test.rb?plain=1#L3 faq.rdoc ../tour.MD].map { url(it) }

  def test_leaves_a_link_to_a_file_of_another_type_as_written = %w[../demos/app.js ../sig/shop/cart.rbs notes.md.txt].each { assert_equal it, url(it) }

  def test_leaves_a_link_off_the_version_as_written = %w[https://example.com/a.rb /lib/shop.rb ../../shop.rb #top link:doc/a.rb].each { assert_equal it, url(it) }

  def test_leads_to_the_page_of_a_file_that_has_one = assert_equal "tour_md.html#start", url("tour.md#start", pages: %w[doc/tour.md])

  private def url(url, pages: [])
    store = RDoc::Store.new(RDoc::Options.new)
    pages.each { store.add_file(it, parser: RDoc::Parser::Simple) }
    RDoculous::RDocLink.new(link: RDoculous::FileLink.new(url:, page: "doc/guide_md.html"), store:).url
  end
end
