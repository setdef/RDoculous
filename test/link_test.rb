# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LinkTest < Minitest::Test
  def test_leads_off_the_site_with_a_scheme_or_from_the_root = assert_equal [true, true, true, false], %w[https://example.com mailto:a@example.com /about guide.html].map { link(it).elsewhere? }

  def test_targets_a_file_beside_its_page = assert_equal "doc/guide.html", link("guide.html#install").target

  def test_targets_a_file_by_a_relative_path = assert_equal "README_md.html", link("../README_md.html").target

  def test_targets_its_own_page_with_a_fragment_alone = assert_equal "doc/tour.html", link("#install").target

  def test_targets_a_file_whose_name_it_escapes = assert_equal "doc/a b.png", link("a%20b.png?size=2").target

  def test_keeps_its_href_in_the_folder_of_its_page = assert_equal RDoculous::Link.new(page: "v1.2/doc/tour.html", href: "guide.html"), link("guide.html").in(RDoculous::SiteFolder.new(["v1.2"]))

  def test_says_where_it_leads_nowhere_from = assert_equal "doc/tour.html links to gide.html, which leads nowhere", link("gide.html").to_s

  def test_targets_a_path_outside_the_site = assert_equal "../outside.html", link("../../outside.html").target

  def test_reaches_a_page_without_a_fragment = assert link("a.html").reaches?(Set[])

  def test_reaches_the_top_with_an_empty_fragment_or_top = assert_equal [true, true, true], %w[a.html# a.html#top a.html#TOP].map { link(it).reaches?(Set[]) }

  def test_reaches_an_anchor_the_page_has = assert link("a.html#install").reaches?(Set["install"])

  def test_reaches_an_anchor_by_its_escaped_name = assert link("a.html#caf%C3%A9").reaches?(Set["café"])

  def test_reaches_an_anchor_by_a_name_whose_percent_sign_starts_no_escape = assert link("a.html#50%25-50%").reaches?(Set["50%-50%"])

  def test_doesn_t_reach_an_anchor_the_page_lacks = refute link("a.html#instal").reaches?(Set["install"])

  def test_reports_an_image_from_outside_the_project_wherever_it_leads
    image = RDoculous::OutsideImage.new(page: "trunk/index.html", href: "../logo.png")

    assert_equal [false, "trunk/index.html shows ../logo.png, which is outside the project's root"], [image.leads_within?(nil), image.to_s]
  end

  def test_reports_an_image_that_leads_nowhere = assert_equal "trunk/index.html shows ./gone.png, which leads nowhere", RDoculous::Image.new(page: "trunk/index.html", href: "./gone.png").to_s

  private def link(href) = RDoculous::Link.new(page: "doc/tour.html", href:)
end
