# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/shop"

class IndexTest < Minitest::Test
  def test_links_to_each_version_newest_first_marking_the_latest = assert_equal(
    [%w[trunk/index.html trunk], %w[v1.3/index.html v1.3.0-rc.1], ["v1.2/index.html", "v1.2.1 (latest)"], %w[v1.1/index.html v1.1.0]],
    front_page.scan(%r{<a href="([^"]+)">([^<]+)</a>})
  )

  def test_marks_its_body_so_that_a_style_sheet_can_single_it_out = assert_includes front_page, '<body class="rdoculous-front-page">'

  def test_names_the_project = assert_includes front_page, "<title>#{File.basename(Shop.repository.root)} documentation</title>"

  def test_leads_to_its_markdown_file = assert_includes front_page, '<link rel="alternate" type="text/markdown" href="index.md">'

  def test_offers_its_markdown_file_to_copy_or_view_after_the_versions = assert_match %r{</ul>\n<div class="rdoculous-actions rdoculous-actions-front">.*<a href="index\.md" type="text/markdown">.*</div>\n</main>}m, front_page

  def test_loads_the_script_of_a_version_s_docs = assert_includes front_page, %(<script src="trunk/rdoculous.js?v=#{RDoculous::VERSION}" data-libraries="libraries" defer></script>)

  # Before the style sheets, so that nothing paints in the other color scheme
  # first.
  def test_loads_the_color_scheme_script_of_the_latest_version_before_the_style_sheets = assert_match %r{<script src="v1\.2/front-scheme\.js"></script>\n<link href=}, front_page

  def test_leads_to_the_llms_txt_that_covers_it = assert_includes front_page, '<link rel="describedby" href="llms.txt">'

  private def front_page = Dir.mktmpdir do |site|
    project = RDoculous::Project.of(RDoculous::Checkout.at(Shop.repository.root, output: "doc"))
    project.front_pages(RDoculous::Theme::Look.of(project, nil, RDoculous::SharedFiles::InTheSite)).first.write(site)
    File.read(File.join(site, "index.html"))
  end
end
