# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class VersionPageTest < Minitest::Test
  def test_leads_a_link_in_rdoc_s_link_scheme_from_the_root_of_the_version = assert_includes(
    render("cart/app_rb.html", "See {the guide}[link:doc/guide_md.html].", part: Parts.placed), '<a href="../../doc/guide_md.html">the guide</a>'
  )

  def test_leads_a_link_in_rdoc_s_link_scheme_from_the_root_as_rdoc_does_at_the_root = assert_includes render("doc/guide_md.html", "See {the tour}[link:doc/tour_md.html]."), '<a href="tour_md.html">the tour</a>'

  def test_shows_an_image_in_rdoc_s_link_scheme_from_the_root_of_the_version = assert_includes(
    render("cart/app_rb.html", "link:doc/images/chart.png", part: Parts.placed), '<img src="../../doc/images/chart.png" />'
  )

  def test_leaves_a_link_whose_url_holds_the_link_scheme_after_its_start = assert_includes(
    render("cart/app_rb.html", "{the search}[https://example.com/?q=link:doc/a.html]", part: Parts.placed), '<a href="https://example.com/?q=link:doc/a.html">the search</a>'
  )

  def test_leaves_a_link_to_a_label_to_rdoc = assert_includes render("cart/app_rb.html", "See {setup}[rdoc-label:setup].", part: Parts.placed), '<a href="#setup">setup</a>'

  private def render(from_path, text, part: nil)
    store = RDoc::Store.new(RDoc::Options.new)
    store.options.place(part) if part
    RDoc::Markup::ToHtmlCrossref.new(from_path, store.add_file("x.rb")).convert(RDoc::Markup.parse(text))
  end
end
