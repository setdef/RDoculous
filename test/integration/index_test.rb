# frozen_string_literal: true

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

  private def front_page = Dir.mktmpdir do |site|
    project = RDoculous::Project.of(RDoculous::Checkout.at(Shop.repository.root, output: nil))
    project.front_pages(RDoculous::Theme::Look.of(project, nil)).first.write(site)
    File.read(File.join(site, "index.html"))
  end
end
