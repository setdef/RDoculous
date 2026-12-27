# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require_relative "test_helper"

class LookalikesTest < Minitest::Test
  def test_prints_nothing_without_a_text = assert_empty report

  def test_prints_the_texts_by_their_pages_under_one_heading = assert_equal <<~TEXT, report(["trunk/Shop.html", "row[i]"], ["trunk/Cart.html", "ENV['PORT']"])
    rdoculous: RDoc made links of these, and they lead nowhere. To write one as code, put <tt> and </tt> around it, as in <tt>row[i]</tt>, with a backslash first when it has an @, as in <tt>\\Shop@v7</tt>:
      trunk/Cart.html: ENV['PORT']
      trunk/Shop.html: row[i]
  TEXT

  def test_prints_a_text_once_with_the_first_page_that_has_it = assert_equal ["  trunk/Shop.html: row[i]"], report(["trunk/Shop.html", "row[i]"], ["latest/Shop.html", "row[i]"], ["trunk/Cart.html", "row[i]"]).lines(chomp: true).drop(1)

  private def report(*texts)
    all = texts.map { |page, text| RDoculous::Lookalike.new(link: RDoculous::Link.new(page:, href: "i"), text:) }
    StringIO.new.tap { RDoculous::Lookalikes.new(all:).report_to(RDoculous::Console.new(out: StringIO.new, err: it)) }.string
  end
end
