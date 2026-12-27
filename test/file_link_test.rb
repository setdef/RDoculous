# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class FileLinkTest < Minitest::Test
  def test_leads_into_the_version_to_any_file = assert_equal %w[demos/app.js doc/guide.md lib/shop/cart.rb], %w[../demos/app.js?plain=1#top guide.md ../lib/shop/cart.rb].map { link(it).in_version }

  def test_leads_into_the_version_reading_the_escapes_of_the_url = assert_equal "doc/my chart é.png", link("my%20chart%20%C3%A9.png").in_version

  def test_leads_into_the_version_from_the_main_page = assert_equal "LICENSE.txt", link("./LICENSE.txt", page: "README_md.html").in_version

  def test_leads_into_the_version_nowhere_off_it = %w[https://example.com/demos/app.js mailto:shop@example.com link:demos/app.js /demos/app.js #top ../../app.js].each { assert_nil link(it).in_version, it }

  def test_leads_to_a_path_in_the_version_from_the_page_keeping_the_query_and_fragment = assert_equal "../demos/app_js.html?plain=1#top", link("../demos/app.js?plain=1#top").with_rest("demos/app_js.html")

  def test_leads_to_a_path_whatever_it_is_called = assert_equal "why%3F/c%23_md.html?plain=1#top", link("why%3F/c%23.md?plain=1#top").with_rest("doc/why?/c#_md.html")

  def test_leads_to_a_path_from_a_page_in_another_folder = assert_equal "../../demos/app_js.html", link("../../demos/app.js", page: "doc/guides/start_md.html").with_rest("demos/app_js.html")

  def test_leads_out_of_the_root_by_a_path_from_it = assert_equal ["../../app.js", "../my docs/a.md", ".."], %w[../../../app.js?plain=1#top ../../my%20docs/a.md ../..].map { link(it).out_of_root }

  def test_leads_out_of_the_root_nowhere_in_it_or_off_the_site = %w[guide.md ../LICENSE #top https://example.com/../../a.md /../a.md link:../a.md].each { assert_nil link(it).out_of_root, it }

  def test_puts_the_query_and_fragment_after_an_address = assert_equal %w[https://example.com/a?plain=1#top https://example.com/a], %w[../../a?plain=1#top ../../a].map { link(it).at("https://example.com/a") }

  private def link(url, page: "doc/guide_md.html") = RDoculous::FileLink.new(url:, page:)
end
