# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class PageUrlTest < Minitest::Test
  def test_leads_a_path_from_the_root_from_the_page = assert_equal "../data/a.csv?raw=1#top", url("/data/a.csv?raw=1#top", "doc/guide_md.html").from_page

  def test_leads_a_relative_path_on_the_main_page_from_its_file_s_folder = assert_equal "profile/images/logo.png", url("images/logo.png", "index.html", "profile/README.md").from_page

  def test_leaves_a_relative_path_on_the_main_page_at_the_root_as_it_is = assert_equal "images/logo.png", url("images/logo.png", "index.html", "README.md").from_page

  def test_leaves_a_relative_path_on_another_page_as_it_is = assert_equal "./images/logo.png", url("./images/logo.png", "profile/README_md.html", "profile/README.md").from_page

  private def url(text, path, file = "doc/guide.md") = RDoculous::PageUrl.new(text:, path:, file: RDoc::TopLevel.new(file))
end
