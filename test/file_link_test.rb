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

  def test_leads_to_a_path_from_a_page_in_another_folder = assert_equal "../../demos/app_js.html", link("../../demos/app.js", page: "doc/guides/start_md.html").with_rest("demos/app_js.html")

  private def link(url, page: "doc/guide_md.html") = RDoculous::FileLink.new(url:, page:)
end
