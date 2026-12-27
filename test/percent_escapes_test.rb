# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class PercentEscapesTest < Minitest::Test
  def test_leaves_each_slash_between_folders_as_it_is = assert_equal "why%3F/guide_md.html", RDoculous::PercentEscapes.write("why?/guide_md.html")

  def test_escapes_a_colon_which_would_end_a_scheme = assert_equal "c%3Ad_md.html", RDoculous::PercentEscapes.write("c:d_md.html")

  def test_escapes_a_backslash_which_a_browser_would_read_as_a_slash = assert_equal "a%5Cb_md.html", RDoculous::PercentEscapes.write('a\b_md.html')
end
