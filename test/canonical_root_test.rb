# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class CanonicalRootTest < Minitest::Test
  TRUNK = RDoculous::SiteFolder.new(["trunk"])

  def test_gives_a_page_the_address_of_its_folder_and_path = assert_equal "https://example.com/docs/trunk/doc/guide_md.html", root("https://example.com/docs/").address(TRUNK, "doc/guide_md.html")

  def test_gives_a_page_its_address_whatever_its_file_is_called = assert_equal "https://example.com/a%20b/trunk/why%3F%20%231/100%25%20%22caf%C3%A9%22_md.html", root("https://example.com/a%20b/").address(TRUNK, 'why? #1/100% "café"_md.html')

  def test_gives_the_same_address_without_the_final_slash = assert_equal root("https://example.com/docs/").address(TRUNK, "index.html"), root("https://example.com/docs").address(TRUNK, "index.html")

  def test_gives_a_page_at_the_site_s_root_the_root_s_address_and_its_path = assert_equal "https://example.com/index.html", root("https://example.com").address(RDoculous::SiteFolder::ROOT, "index.html")

  def test_gives_a_folder_its_address_with_a_final_slash = assert_equal %w[https://example.com/docs/trunk/ https://example.com/docs/], [TRUNK, RDoculous::SiteFolder::ROOT].map { root("https://example.com/docs").address(it, "") }

  def test_reads_an_absolute_http_or_https_address = assert_equal [true] * 5, %w[https://example.com https://example.com/docs/ http://example.com:8080/docs HTTPS://example.com https://127.0.0.1/a%20b/].map { RDoculous::CanonicalRoot.address?(it) }

  def test_is_no_address_without_http_or_https_and_a_host = assert_equal [false] * 8, ["", "docs/", "/docs/", "example.com/docs", "ftp://example.com/", "https:/docs/", "https://", "mailto:docs"].map { RDoculous::CanonicalRoot.address?(it) }

  def test_is_no_address_of_a_folder_with_a_query_a_fragment_or_a_space = assert_equal [false] * 3, ["https://example.com/?page=1", "https://example.com/#docs", "https://example.com/my docs/"].map { RDoculous::CanonicalRoot.address?(it) }

  def test_gives_no_address_without_the_setting = assert_nil RDoculous::NoCanonicalRoot::NONE.address(TRUNK, "index.html")

  def test_counts_over_another_root = assert_equal "https://example.com/trunk/index.html", root("https://example.com").or("https://example.org").address(TRUNK, "index.html")

  def test_takes_another_root_without_the_setting = assert_equal ["https://example.org/trunk/index.html", nil], ["https://example.org", nil].map { RDoculous::NoCanonicalRoot::NONE.or(it).address(TRUNK, "index.html") }

  private def root(url) = RDoculous::CanonicalRoot.new(url)
end
