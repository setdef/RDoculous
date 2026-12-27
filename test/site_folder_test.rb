# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SiteFolderTest < Minitest::Test
  RELEASE = RDoculous::SiteFolder.new(["v1.2"])

  ROOT = RDoculous::SiteFolder::ROOT

  def test_is_a_folder_of_the_site = assert_equal Pathname("/site/v1.2"), RELEASE.in("/site")

  def test_is_the_site_itself_at_the_root = assert_equal Pathname("/site"), ROOT.in("/site")

  def test_has_its_path_from_the_site_s_root = assert_equal %w[v1.2 docs/v1], [RELEASE.path, RDoculous::SiteFolder.new(%w[docs v1]).path]

  def test_knows_whether_it_is_the_root = assert_equal [true, false], [ROOT.root?, RELEASE.root?]

  def test_has_an_empty_path_at_the_root = assert_equal "", ROOT.path

  def test_leads_a_page_s_path_from_the_site_s_root = assert_equal "v1.2/doc/guide_md.html", RELEASE.join("doc/guide_md.html")

  def test_leaves_a_page_s_path_as_it_is_at_the_root = assert_equal "doc/guide_md.html", ROOT.join("doc/guide_md.html")

  def test_has_the_path_of_a_copy_of_a_file_by_the_file_s_name = assert_equal "v1.2/custom.css", RELEASE.copy_of("/sheets/custom.css")

  def test_leads_from_a_page_up_out_of_the_folder_to_the_site_s_root = assert_equal Pathname("../.."), RELEASE.root_from("..")

  def test_leads_from_a_page_at_the_folder_s_top_to_the_site_s_root = assert_equal Pathname(".."), RELEASE.root_from(".")

  def test_leads_from_a_page_at_the_root_to_the_root = assert_equal Pathname("."), ROOT.root_from(".")

  def test_counts_each_folder_down_from_the_root = assert_equal Pathname("../.."), RDoculous::SiteFolder.new(%w[docs v1]).root_from(".")
end
