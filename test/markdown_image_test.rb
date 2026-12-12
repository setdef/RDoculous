# frozen_string_literal: true

require_relative "test_helper"

class MarkdownImageTest < Minitest::Test
  def test_keeps_an_alt_text_of_several_words_whole = assert_equal %(<img src="chart.png" alt="A chart">), image("![A chart](chart.png)")

  def test_keeps_a_sentence_s_punctuation_in_the_alt_text = assert_equal(
    %(<img src="images/tape.webp" alt="Pym, the red rabbit: a machine sorts the balls.">),
    image("![Pym, the red rabbit: a machine sorts the balls.](images/tape.webp)")
  )

  def test_shows_the_text_around_an_image_beside_it = assert_equal %(\n<p>See <img src="chart.png" alt="A chart"> here.</p>\n), render("See ![A chart](chart.png) here.")

  def test_keeps_each_image_s_alt_text_in_a_paragraph_of_several = assert_equal(
    %(\n<p><img src="a.png" alt="one"> and <img src="b.png" alt="two words"></p>\n),
    render("![one](a.png) and ![two words](b.png)")
  )

  def test_keeps_the_alt_text_of_an_image_inside_a_link = assert_equal(
    %(\n<p><a href="https://example.com"><img src="badge.svg" alt="License: MIT"></a></p>\n),
    render("[![License: MIT](badge.svg)](https://example.com)")
  )

  def test_keeps_the_alt_text_of_an_image_inside_a_reference_link = assert_equal(
    %(\n<p><a href="https://example.com"><img src="badge.svg" alt="The build"></a></p>\n),
    render("[![The build](badge.svg)][ci]\n\n[ci]: https://example.com")
  )

  def test_gives_the_plain_text_of_markup_in_the_alt_text = assert_equal(
    %(<img src="chart.png" alt="A bold chart of code">),
    image("![A **bold** chart of `code`](chart.png)")
  )

  def test_keeps_an_escaped_markup_character_in_the_alt_text = assert_equal %(<img src="chart.png" alt="a *b* c">), image("![a \\*b\\* c](chart.png)")

  def test_keeps_an_image_with_no_alt_text_as_rdoc_renders_it = assert_equal %(<img src="chart.png">), image("![](chart.png)")

  def test_keeps_a_one_word_alt_text_as_rdoc_writes_it = assert_equal "rdoc-image:chart.png:chart", markup("rdoc-image:chart.png:chart")

  def test_braces_an_alt_text_with_a_space = assert_equal "{rdoc-image:chart.png:A chart}", markup("rdoc-image:chart.png:A chart")

  def test_keeps_the_colons_of_the_image_s_url = assert_equal "{rdoc-image:https://example.com/chart.png:A chart}", markup("rdoc-image:https://example.com/chart.png:A chart")

  def test_unbraces_every_braced_image_in_a_text = assert_equal "rdoc-image:a.png:A b and rdoc-image:c.png:C d", RDoculous::MarkdownImage.unbrace("{rdoc-image:a.png:A b} and {rdoc-image:c.png:C d}")

  def test_leaves_an_alt_text_with_a_brace_unbraced = assert_equal "rdoc-image:chart.png:a \\{b\\} c", markup("rdoc-image:chart.png:a {b} c")

  def test_gives_a_heading_s_text_without_the_braces = assert_equal "A logo Shop", RDoc::Markdown.parse("# ![A logo](logo.png) Shop\n").table_of_contents.first.plain_html

  def test_renders_a_heading_s_image_whole = assert_includes render("# ![A logo](logo.png) Shop"), %(<img src="logo.png" alt="A logo"> Shop</a></h1>)

  private def image(markdown) = render(markdown)[/<img [^>]*>/]

  private def render(markdown) = RDoc::Markup::ToHtml.new.convert(RDoc::Markdown.parse(markdown))

  private def markup(link) = RDoculous::MarkdownImage.new(link).to_s
end
