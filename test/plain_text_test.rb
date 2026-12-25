# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class PlainTextTest < Minitest::Test
  def test_reads_html_as_a_browser_does = assert_equal "The guide & more", RDoculous::PlainText.of(%(The <span title="a > b">guide</span><!-- <b> --> &amp; more))
end
