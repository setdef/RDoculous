# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class TagTest < Minitest::Test
  def test_lists_the_href_of_each_link = assert_equal %w[a.html b.html#c], hrefs(%(<p><a href="a.html">A</a> <a class="x" href="b.html#c">B</a></p>))

  def test_reads_an_href_in_single_quotes_or_none_in_any_case = assert_equal %w[a.html b.html], hrefs(%(<A HREF='a.html'>A</A><a href=b.html>B</a>))

  def test_decodes_the_characters_html_escapes_in_an_href = assert_equal ["a.html?x=1&y=2"], hrefs(%(<a href="a.html?x=1&amp;y=2">A</a>))

  def test_leaves_out_a_link_without_an_href_and_the_href_of_another_tag = assert_empty hrefs(%(<a id="x">X</a><link href="style.css"><area href="map.html">))

  def test_reads_a_tag_whose_attribute_holds_a_greater_than_sign = assert_equal %w[a.html], hrefs(%(<a title="1 > 0" href="a.html">A</a>))

  def test_leaves_out_links_in_comments_scripts_and_style_sheets = assert_empty hrefs(<<~HTML)
    <!-- <a href="old.html">Old</a> -->
    <script>let link = '<a href="x.html">';</script>
    <STYLE>a::after { content: '<a href="y.html">' }</STYLE>
  HTML

  def test_leaves_out_links_in_the_text_of_a_text_area_and_a_title = assert_empty hrefs(%(<textarea><a href="x.html"></textarea><title><a href="y.html"></title>))

  def test_reads_the_links_inside_each_noscript_element = assert_equal %w[a.html b.html c.html d.html], hrefs(%(<noscript><a href="a.html">A</a></noscript><a href="b.html">B</a><noscript><a href="c.html">C</a><noscript><a href="d.html">D</a></noscript>)).sort

  def test_reads_no_tag_across_two_noscript_elements = assert_empty hrefs(%(<noscript><a href="a.html</noscript><noscript>">A</a></noscript>))

  def test_reads_an_id_inside_a_noscript_element = assert_equal %w[top], anchors(%(<noscript><h1 id="top">T</h1></noscript>))

  def test_reads_the_end_of_a_script_that_has_a_space_before_its_closing_bracket = assert_equal %w[a.html], hrefs(%(<script>'<a href="x.html">'</script ><a href="a.html">A</a>))

  def test_reads_attributes_that_have_more_than_one_space_between_them = assert_equal %w[a.html], hrefs(%(<a  class="x"  href="a.html">A</a>))

  def test_reads_an_attribute_with_no_value_beside_an_href = assert_equal %w[a.html], hrefs(%(<a download href="a.html">A</a>))

  def test_reads_spaces_around_an_equals_sign_and_before_the_closing_bracket = assert_equal %w[a.html b.html], hrefs(%(<a href = "a.html" >A</a><a href="b.html" />))

  def test_reads_an_attribute_with_no_value_as_empty = assert_equal({ "download" => "", "href" => "a.html" }, RDoculous::HtmlPage::Tag.all(%(<A download HREF="a.html">A</A>)).fetch(0).attributes)

  def test_lists_the_urls_a_tag_shows_or_links_to = assert_equal %w[a.html logo.png data.csv], urls(%(<a href="a.html">A</a><img src="logo.png" alt="Logo"><a href="data.csv">D</a>))

  def test_lists_the_urls_of_the_longer_description_of_an_image_and_the_source_of_a_quote = assert_equal %w[logo.png logo.txt source.html], urls(%(<img src="logo.png" longdesc="logo.txt"><q cite="source.html">Q</q>))

  def test_lists_the_urls_of_a_srcset_without_their_descriptors = assert_equal %w[dark.png wide.png], urls(%(<source srcset="dark.png 1x, wide.png 640w">))

  def test_lists_the_urls_of_a_srcset_that_a_comma_alone_separates = assert_equal %w[a.png b.png], urls(%(<source srcset="a.png, b.png">))

  def test_lists_the_urls_of_a_srcset_without_their_fractional_descriptors = assert_equal %w[a.png b.png], urls(%(<source srcset="a.png 1.5x, b.png 1.25x">))

  def test_lists_a_url_that_ends_like_a_descriptor = assert_equal %w[logo2x], urls(%(<source srcset="logo2x 2x">))

  def test_lists_a_url_that_starts_like_a_descriptor = assert_equal %w[2x.png], urls(%(<source srcset="2x.png">))

  def test_lists_each_url_without_the_spaces_and_line_breaks_that_a_browser_ignores = assert_equal ["a b.html", "logo.png", "chart.png"], urls(%(<a href=" a b.html\n">A</a><img src="\n  logo.png "><img src="cha\r\n\trt.png">))

  def test_lists_the_images_a_tag_shows_and_its_other_media = assert_equal [[%w[a.png b.png c.png], []], [%w[d.png], %w[e.mp4]], [[], []]], [%(<img src="a.png" srcset="b.png 1x, c.png 2x" longdesc="a.txt">), %(<source src="e.mp4" srcset="d.png">), %(<a href="a.html">A</a>)].map { |html| RDoculous::HtmlPage::Tag.all(html).fetch(0).then { [it.images, it.media] } }

  def test_leaves_out_a_tag_s_attribute_that_is_no_url = assert_empty urls(%(<a id="x">X</a><link href="style.css"><img alt="none">))

  def test_lists_each_id_and_the_name_of_each_link_as_anchors = assert_equal %w[top install old], anchors(%(<h1 id="top">T</h1><h2 id='install'>I</h2><a name="old"></a><input name="query">))

  private def urls(html) = RDoculous::HtmlPage::Tag.urls(html)

  private def hrefs(html) = RDoculous::HtmlPage::Tag.all(html).filter_map(&:href)

  private def anchors(html) = RDoculous::HtmlPage::Tag.all(html).flat_map(&:anchors)
end
