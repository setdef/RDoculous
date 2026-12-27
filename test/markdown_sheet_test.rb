# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class MarkdownSheetTest < Minitest::Test
  Nodes = RDoculous::MarkdownFiles::Nodes

  Subject = Data.define(:path, :blocks)

  # How deep Ruby's stack goes depends on the system.
  Endless = Data.define(:path) { def blocks = blocks }

  Alone = Data.define { def nodes(_page) = [] }

  # commonmarker allows 1,000 nodes inside each other.
  DEEP = 1001.times.reduce(Nodes.sentence("Tea.")) { |inner, _| Nodes.holding(:block_quote, [inner]) }

  REFERRAL = "[Shop trunk documentation](../index.md)\n\nThis page has lists that nest too deep for Markdown. Its text is on [the page in HTML](teas_txt.html).\n"

  def test_has_the_first_line_and_what_the_page_has = assert_equal "[Shop trunk documentation](../index.md)\n\nTea.\n", text(Subject.new("docs/teas_txt.html", [Nodes.sentence("Tea.")]))

  def test_leads_to_a_page_whose_text_nests_too_deep_for_commonmarker = assert_equal REFERRAL, text(Subject.new("docs/teas_txt.html", [DEEP]))

  def test_leads_to_a_page_whose_text_nests_too_deep_for_ruby_s_stack = assert_equal REFERRAL, text(Endless.new("docs/teas_txt.html"))

  def test_leads_to_such_a_page_whatever_its_file_is_called = assert_includes text(Endless.new("docs/ready? #1_txt.html")), "[the page in HTML](ready%3F%20%231_txt.html)."

  private def text(subject) = RDoculous::MarkdownFiles::Sheet.new(title: "Shop trunk", subject:, standing: Alone.new).text
end
