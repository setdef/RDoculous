# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class FileUrlTest < Minitest::Test
  def test_leads_a_path_from_the_file_s_folder_to_the_root_of_the_version = assert_equal "/profile/images/logo.png", url("images/logo.png").from_root

  def test_keeps_the_parent_folder_for_the_page_to_lead_from = assert_equal "/profile/../LICENSE.txt", url("../LICENSE.txt").from_root

  def test_keeps_the_query_and_the_fragment = assert_equal "/profile/guide.md?a=1#top", url("guide.md?a=1#top").from_root

  def test_leaves_a_path_as_it_is_for_a_file_at_the_root = assert_equal "images/logo.png", url("images/logo.png", folder: ".").from_root

  def test_leaves_a_url_with_a_scheme_as_it_is = assert_equal "https://example.com/a", url("https://example.com/a").from_root

  def test_leaves_a_path_from_the_root_as_it_is = assert_equal "/doc/a.md", url("/doc/a.md").from_root

  def test_leaves_a_fragment_alone_as_it_is = assert_equal "#top", url("#top").from_root

  def test_leaves_a_query_alone_as_it_is = assert_equal "?a=1", url("?a=1").from_root

  private def url(text, folder: "profile") = RDoculous::FileUrl.new(text:, folder:)
end
