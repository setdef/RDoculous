# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class PageUrlTest < Minitest::Test
  def test_leads_a_path_from_the_root_from_the_page = assert_equal "../data/a.csv?raw=1#top", url("/data/a.csv?raw=1#top", "doc/guide_md.html").from_page

  def test_leads_a_relative_path_on_the_main_page_from_its_file_s_folder = assert_equal "profile/images/logo.png", url("images/logo.png", "index.html", "profile/README.md").from_page

  def test_leads_a_relative_path_on_the_main_page_from_its_file_s_folder_whatever_it_is_called = assert_equal "why%3F%20%231/a%20b.png", url("a%20b.png", "index.html", "why? #1/README.md").from_page

  def test_leaves_a_relative_path_on_the_main_page_at_the_root_as_it_is = assert_equal "images/logo.png", url("images/logo.png", "index.html", "README.md").from_page

  def test_leaves_a_relative_path_on_another_page_as_it_is = assert_equal "./images/logo.png", url("./images/logo.png", "profile/README_md.html", "profile/README.md").from_page

  # RDoc writes a dot in a folder's name as an underscore in its pages' paths.
  def test_leads_a_relative_path_from_the_file_s_folder_when_its_name_has_a_dot = assert_equal %w[../v1.x/logo.png ../v1.x/../../README.md], %w[logo.png ../../README.md].map { url(it, "docs/v1_x/old_md.html", "docs/v1.x/old.md").from_page }

  def test_leads_a_relative_path_from_the_file_s_folder_on_the_main_page_s_copy = assert_equal "logo.png", url("logo.png", "profile/README_md.html", "profile/README.md").from_page

  def test_leads_a_path_from_the_repository_s_root_into_the_project = assert_equal "tour.md", url("/gems/cart/doc/tour.md", "doc/guide_md.html", part: CART).from_page

  def test_leads_a_path_from_the_repository_s_root_out_of_the_project = assert_equal %w[../../../doc/tour.md#a ../../LICENSE], [url("/doc/tour.md#a", "doc/guide_md.html", part: CART), url("/LICENSE", "index.html", "profile/README.md", part: CART)].map(&:from_page)

  def test_leads_a_relative_path_on_the_main_page_from_its_file_s_folder_in_the_project = assert_equal "profile/images/logo.png", url("images/logo.png", "index.html", "profile/README.md", part: CART).from_page

  def test_leads_a_relative_path_from_the_folder_of_the_main_page_s_file = assert_equal "profile/images/logo.png", url("images/logo.png", "index.html", "profile/README.md").from_folder

  CART = Parts.docs(surroundings: RDoculous::Surroundings::NONE.with(root: RDoculous::RootPath.new("gems/cart/")))

  private def url(text, path, file = "doc/guide.md", part: Parts.docs)
    options = RDoc::Options.new.tap { it.place(part) }
    RDoculous::PageUrl.new(text:, path:, file: RDoc::Store.new(options).add_file(file))
  end
end
