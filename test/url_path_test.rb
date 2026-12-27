# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class UrlPathTest < Minitest::Test
  def test_ends_at_the_query_or_the_fragment = assert_equal ["a%20b.md", "a.md", "", "a.md"], %w[a%20b.md?plain=1#top a.md#x?y #top a.md].map { path(it).to_s }

  def test_is_replaced_before_the_query_and_the_fragment = assert_equal %w[b.html?plain=1#top b.html#x b.html], %w[a.md?plain=1#top a.md#x a.md].map { path(it).replaced("b.html") }

  private def path(url) = RDoculous::UrlPath.new(url)
end
