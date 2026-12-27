# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class RelativeUrlTest < Minitest::Test
  def test_leads_from_a_page_to_a_file_in_another_folder = assert_equal "../examples/cart/app_rb.html", RDoculous::RelativeUrl.to_file("docs/guide_md.html", "examples/cart/app_rb.html")

  def test_escapes_each_character_that_means_something_in_a_url = assert_equal "ready%3F%20%231%20%22100%25%22%20%26%20%2541%5Cn_md.html", RDoculous::RelativeUrl.to_file("index.html", 'ready? #1 "100%" & %41\n_md.html')

  def test_escapes_a_colon_which_would_end_a_scheme = assert_equal "c%3Ad_md.html", RDoculous::RelativeUrl.to_file("docs/index.html", "docs/c:d_md.html")

  def test_escapes_a_letter_outside_ascii = assert_equal "caf%C3%A9_md.html", RDoculous::RelativeUrl.to_file("index.html", "café_md.html")

  def test_leads_to_a_file_beside_the_page_whatever_their_folder_is_called = assert_equal "guide_md.html", RDoculous::RelativeUrl.to_file("why? #1/index.html", "why? #1/guide_md.html")

  def test_leads_through_a_folder_to_a_file_in_it = assert_equal "../why%3F%20%231/guide_md.html", RDoculous::RelativeUrl.below("..", "why? #1/guide_md.html")

  def test_leads_into_and_out_of_a_folder_whatever_it_is_called = assert_equal %w[why%3F%20%231/guide_md.html ../README_md.html], [%w[index.html why?\ #1/guide_md.html], %w[why?\ #1/index.html README_md.html]].map { RDoculous::RelativeUrl.to_file(*it) }
end
