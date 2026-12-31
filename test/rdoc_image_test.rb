# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class RDocImageTest < Minitest::Test
  def test_has_the_source_without_the_alt_text = assert_equal "a/b.png", image("rdoc-image:a/b.png:A cup: green").source

  def test_has_the_whole_source_on_another_host = assert_equal "https://example.com/a.png", image("rdoc-image:https://example.com/a.png:A cup").source

  def test_has_no_source_in_another_scheme = assert_nil image("rdoc-ref:notes-rdoc-image:a.png").source

  def test_changes_the_source_alone = assert_equal "rdoc-image:../a.png:a.png", image("rdoc-image:a.png:a.png").map { "../#{it}" }

  def test_leaves_a_url_in_another_scheme_as_it_is = assert_equal "rdoc-ref:Cart", image("rdoc-ref:Cart").map { "../#{it}" }

  def test_is_dropped_when_rdoc_makes_it_of_a_link_and_leaves_out_the_text = assert_equal [true, false, false], [['<img src="a.png" />', ""], ['<img src="a.png" />', "link:a.png"], ['<a href="a.html"></a>', ""]].map { RDoculous::RDocImage.dropped?(*it) }

  private def image(text) = RDoculous::RDocImage.new(text:)
end
