# frozen_string_literal: true

require_relative "test_helper"

class HtmlPageTest < Minitest::Test
  def test_lists_the_href_of_each_link = assert_equal %w[a.html b.html#c], page(%(<p><a href="a.html">A</a> <a class="x" href="b.html#c">B</a></p>)).hrefs

  def test_reads_an_href_in_single_quotes_or_none_in_any_case = assert_equal %w[a.html b.html], page(%(<A HREF='a.html'>A</A><a href=b.html>B</a>)).hrefs

  def test_decodes_the_characters_html_escapes_in_an_href = assert_equal ["a.html?x=1&y=2"], page(%(<a href="a.html?x=1&amp;y=2">A</a>)).hrefs

  def test_leaves_out_a_link_without_an_href_and_the_href_of_another_tag = assert_empty page(%(<a id="x">X</a><link href="style.css"><area href="map.html">)).hrefs

  def test_reads_a_tag_whose_attribute_holds_a_greater_than_sign = assert_equal %w[a.html], page(%(<a title="1 > 0" href="a.html">A</a>)).hrefs

  def test_leaves_out_links_in_comments_scripts_and_style_sheets = assert_empty page(<<~HTML).hrefs
    <!-- <a href="old.html">Old</a> -->
    <script>let link = '<a href="x.html">';</script>
    <STYLE>a::after { content: '<a href="y.html">' }</STYLE>
  HTML

  def test_reads_the_end_of_a_script_that_has_a_space_before_its_closing_bracket = assert_equal %w[a.html], page(%(<script>'<a href="x.html">'</script ><a href="a.html">A</a>)).hrefs

  def test_reads_attributes_that_have_more_than_one_space_between_them = assert_equal %w[a.html], page(%(<a  class="x"  href="a.html">A</a>)).hrefs

  def test_reads_an_attribute_with_no_value_beside_an_href = assert_equal %w[a.html], page(%(<a download href="a.html">A</a>)).hrefs

  def test_reads_spaces_around_an_equals_sign_and_before_the_closing_bracket = assert_equal %w[a.html b.html], page(%(<a href = "a.html" >A</a><a href="b.html" />)).hrefs

  def test_reads_an_attribute_with_no_value_as_empty = assert_equal({ "download" => "", "href" => "a.html" }, RDoculous::HtmlPage::Tag.of("A", %( download href="a.html")).attributes)

  def test_lists_the_urls_a_tag_shows_or_links_to = assert_equal %w[a.html logo.png data.csv], urls(%(<a href="a.html">A</a><img src="logo.png" alt="Logo"><a href="data.csv">D</a>))

  def test_lists_the_urls_of_a_srcset_without_their_descriptors = assert_equal %w[dark.png wide.png], urls(%(<source srcset="dark.png 1x, wide.png 640w">))

  def test_lists_the_urls_of_a_srcset_that_a_comma_alone_separates = assert_equal %w[a.png b.png], urls(%(<source srcset="a.png, b.png">))

  def test_lists_the_urls_of_a_srcset_without_their_fractional_descriptors = assert_equal %w[a.png b.png], urls(%(<source srcset="a.png 1.5x, b.png 1.25x">))

  def test_lists_a_url_that_ends_like_a_descriptor = assert_equal %w[logo2x], urls(%(<source srcset="logo2x 2x">))

  def test_lists_a_url_that_starts_like_a_descriptor = assert_equal %w[2x.png], urls(%(<source srcset="2x.png">))

  def test_leaves_out_a_tag_s_attribute_that_is_no_url = assert_empty urls(%(<a id="x">X</a><link href="style.css"><img alt="none">))

  def test_lists_each_id_and_the_name_of_each_link_as_anchors = assert_equal %w[top install old], page(%(<h1 id="top">T</h1><h2 id='install'>I</h2><a name="old"></a><input name="query">)).anchors.to_a

  def test_reads_a_page_from_a_folder = Dir.mktmpdir do |folder|
    FileUtils.mkdir_p(File.join(folder, "doc"))
    File.write(File.join(folder, "doc/a.html"), %(<a href="b.html">B</a>))

    assert_equal ["doc/a.html", %w[b.html]], RDoculous::HtmlPage.read(folder, "doc/a.html").then { [it.path, it.hrefs] }
  end

  private def urls(html) = RDoculous::HtmlPage::Tag.urls(html)

  private def page(html) = RDoculous::HtmlPage.new(path: "a.html", html:)
end
