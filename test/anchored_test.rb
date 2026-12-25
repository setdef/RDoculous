# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class AnchoredTest < Minitest::Test
  class Marking
    def anchor(fragment) = "<#{fragment}>"
  end

  def test_anchors_the_fragment = assert_equal "tour_md.html?plain=1#<start>", anchored("tour_md.html?plain=1#start")

  def test_anchors_everything_after_the_first_hash_once = assert_equal "a#<b#>", anchored("a#b#")

  def test_anchors_a_fragment_that_holds_a_line_break = assert_equal "a#<b\nc>", anchored("a#b\nc")

  def test_leaves_a_url_without_a_fragment_as_it_is = assert_equal "tour_md.html", anchored("tour_md.html")

  private def anchored(url) = RDoculous::GitHubMarkdown::Anchored.new(url:, destination: Marking.new).to_s
end
