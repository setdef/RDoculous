# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/markup"

class MarkdownProseTest < Minitest::Test
  def test_marks_emphasis_and_code = assert_equal "*a* **b** ~~c~~ `d` **e f**\n", markdown("_a_ *b* <del>c</del> +d+ <b>e f</b>")

  def test_escapes_what_markdown_would_read_as_markup = assert_equal "\\*args, foo\\_bar, \\[x\\], and \\<div\\>\n", markdown("*args, foo_bar, [x], and <div>")

  def test_keeps_the_characters_of_code = assert_equal "`a < b & c`\n", markdown("<tt>a < b & c</tt>")

  def test_joins_the_lines_of_a_paragraph_as_rdoc_does = assert_equal "One two.\n", markdown("One\ntwo.")

  def test_breaks_a_line_where_the_markup_does = assert_equal "One\\\ntwo.\n", markdown("One<br>two.")

  def test_links_a_name_to_the_markdown_file_of_its_page = assert_equal "Pour a [`Cup`](Teapot/Cup.md) by [`brew`](Teapot.md#method-i-brew).\n", markdown("Pour a Cup by #brew.")

  def test_links_the_words_that_the_run_s_options_link = assert_equal "Pour a Cup by [`#brew`](Teapot.md#method-i-brew).\n", markdown("Pour a Cup by #brew.", options: { "autolink_excluded_words" => %w[Cup], "show_hash" => true })

  def test_links_a_label_to_the_markdown_file_of_the_page_it_names = assert_equal "See [the *cup*](Teapot/Cup.md).\n", markdown("See {the _cup_}[rdoc-ref:Teapot::Cup].")

  def test_links_a_file_to_the_markdown_file_of_its_page = assert_equal "See [the guide](doc/guide_md.md#start).\n", markdown("See {the guide}[doc/guide.md#start].")

  def test_leads_a_link_off_the_site_as_the_page_does = assert_equal "See [the RFC](https://example.com/a.html).\n", markdown("See {the RFC}[https://example.com/a.html].")

  def test_says_nothing_of_a_reference_that_leads_nowhere = assert_silent { markdown("See rdoc-ref:Gone.") }

  def test_shows_an_image_with_its_text = assert_equal "![Tea](tea.png)\n", markdown("rdoc-image:tea.png:Tea")

  def test_shows_an_image_without_a_text = assert_equal "![](tea.png)\n", markdown("rdoc-image:tea.png")

  def test_links_a_footnote_by_its_number = assert_equal "Tea[1](#foottext-1).\n\n-----\n\n[1](#footmark-1) Hot.\n", markdown("Tea[^1].\n\n[^1]: Hot.\n", parser: RDoc::Markdown)

  def test_puts_no_heading_below_the_sixth_level = assert_equal "###### A\n", written(RDoc::Markup::Heading.new(7, "A"))

  def test_marks_a_heading_s_text = assert_equal "# The *cup*\n", markdown("= The _cup_")

  def test_names_code_that_parses_as_ruby_ruby = assert_equal "```ruby\nputs 1\n\nputs 2\n```\n", markdown("  puts 1\n\n  puts 2\n")

  def test_names_no_language_for_other_code = assert_equal "```\nnot ruby (((\n```\n", markdown("  not ruby (((")

  def test_names_the_language_that_the_author_named = assert_equal "```c\nint x;\n```\n", markdown("```c\nint x;\n```\n", parser: RDoc::Markdown)

  def test_lists_with_bullets = assert_equal "- one\n- two\n  - three\n", markdown("* one\n* two\n  * three")

  def test_lists_with_numbers = assert_equal "1. one\n2. two\n", markdown("1. one\n2. two")

  def test_has_two_letters_after_the_twenty_sixth_item = assert_equal "- z: tea\n- aa: tea\n", markdown("a. tea\n" * 27).lines.last(2).join

  def test_keeps_the_letters_of_a_list = assert_equal ["- a: one\n- b: two\n", "- A: one\n- B: two\n"], ["a. one\nb. two", "A. one\nB. two"].map { markdown(it) }

  def test_puts_a_term_before_what_it_means = assert_equal "- `size`: How *big*.\n- hot: Yes.\n", markdown("[+size+] How _big_.\n[hot] Yes.")

  def test_puts_the_terms_that_share_a_meaning_together = assert_equal "- a, b: Both.\n", markdown("a::\nb:: Both.")

  def test_lists_a_second_meaning_of_a_term_without_the_term = assert_equal "- tea: Hot.\n- Strong.\n", markdown("tea\n:   Hot.\n\n:   Strong.\n", parser: RDoc::Markdown)

  def test_puts_a_term_before_anything_but_a_paragraph_on_a_line_of_its_own = assert_equal "- hot\n  - one\n", markdown("hot::\n  * one")

  def test_puts_a_term_on_the_line_of_a_first_paragraph_that_other_blocks_follow = assert_equal "- hot: Yes.\n  - one\n", markdown("hot::\n  Yes.\n\n  * one")

  def test_keeps_a_term_without_a_meaning = assert_equal "- hot\n", markdown("[hot]")

  def test_leaves_a_line_between_items_of_several_blocks = assert_equal "- one\n  \n  more\n\n- two\n", markdown("* one\n\n  more\n\n* two")

  def test_shows_a_table_with_the_sides_of_its_columns = assert_equal "| a | b |\n| :-- | --- |\n| *1* | 2 |\n", markdown("| a | b |\n|:--|---|\n| *1* | 2 |\n", parser: RDoc::Markdown)

  def test_keeps_every_cell_of_a_row_longer_than_the_header = assert_equal "| a |  |\n| --- | --- |\n| 1 | 2 |\n", written(RDoc::Markup::Table.new(%w[a], [], [%w[1 2]]))

  def test_fills_a_row_shorter_than_the_header = assert_equal "| a | b |\n| --- | --- |\n| 1 |  |\n", written(RDoc::Markup::Table.new(%w[a b], [nil, nil], [%w[1]]))

  def test_quotes_a_quotation = assert_equal "> Tea.\n> \n> Hot.\n", markdown(">>>\n  Tea.\n\n  Hot.")

  def test_draws_a_line = assert_equal "One\n\n-----\n\nTwo\n", markdown("One\n\n---\n\nTwo")

  def test_keeps_raw_html = assert_equal "<div>\n<b>x</b>\n</div>\n", written(RDoc::Markup::Raw.new("<div>", "<b>x</b>", "</div>"))

  def test_leaves_out_what_the_page_hides = assert_equal ["<p>Tea.</p>\n", ""], ["<!-- secret --><p>Tea.<script>secret()</script></p>", "<!-- secret -->"].map { written(RDoc::Markup::Raw.new(it)) }

  def test_writes_nothing_of_raw_html_that_a_browser_could_read_in_more_than_one_way = assert_equal "", written(RDoc::Markup::Raw.new("<p>Tea.</p><frameset><script>1</script>"))

  def test_writes_nothing_of_comments_on_lines_of_their_own = assert_equal "", written(RDoc::Markup::Raw.new("<!-- secret -->", "<!-- secret -->"))

  def test_keeps_only_a_video_that_is_an_attachment_on_github = assert_equal "Tea.\n", written(RDoc::Markup::Raw.new(%(<video src="https://example.com/tea.mp4">Tea.</video>)))

  def test_keeps_no_url_of_a_link_in_raw_html_that_runs_a_script = assert_equal "<p><a>Tea</a></p>\n", written(RDoc::Markup::Raw.new(%(<p><a href="javascript:alert(1)">Tea</a></p>)))

  def test_writes_no_link_that_runs_a_script_of_the_text_of_raw_html = assert_equal "\\[Tea\\](javascript:alert(1))\n", written(RDoc::Markup::Raw.new("<form>\n[Tea](javascript:alert(1))\n</form>"))

  def test_spells_an_address_in_raw_html_that_runs_a_script = assert_equal "\\<javascript:alert(1)\\>\n", written(RDoc::Markup::Raw.new("<form>\n<javascript:alert(1)>\n</form>"))

  def test_leads_a_link_in_raw_html_to_the_markdown_file_of_its_page = assert_equal %(<p><a href="Teapot/Cup.md">A cup</a> <a href="/a.png">a</a></p>\n), written(RDoc::Markup::Raw.new(%(<p><a href="Teapot/Cup.html">A cup</a> <a href="/a.png">a</a></p>)))

  def test_keeps_the_spaces_and_blank_lines_of_code = assert_equal "```ruby\nif a\n  b  = 1\n\n\n  c\nend\n```\n", markdown("```ruby\nif a\n  b  = 1\n\n\n  c\nend\n```\n", parser: RDoc::Markdown)

  def test_keeps_a_bar_in_the_code_of_a_table = assert_equal "| a |\n| --- |\n| `x\\|y` |\n", written(RDoc::Markup::Table.new(%w[a], [nil], [["<tt>x|y</tt>"]]))

  def test_shows_each_document_of_a_class_that_several_files_describe = assert_equal "One.\n\nTwo.\n", written(RDoc::Markup::Document.new(*%w[One. Two.].map { RDoc::Markup::Parser.parse(it) }))

  private def markdown(...) = Markup.markdown(...)

  private def written(element) = Markup.written(Markup.prose.blocks([element]))
end

class MarkdownOpenNodesTest < Minitest::Test
  Nodes = RDoculous::MarkdownFiles::Nodes

  def test_has_the_whole_line_while_an_element_is_open
    line = RDoculous::MarkdownFiles::OpenNodes.new
    line.write("Hot ")
    line.open(Commonmarker::Node.new(:emph))
    line.write("tea")

    assert_equal "Hot *tea*\n", Markup.written([Nodes.paragraph(line.nodes)])
  end
end

class MarkdownOutlineTest < Minitest::Test
  def test_puts_the_highest_heading_at_the_first_level = assert_equal "# A\n\n## B\n\n# C\n", topped("== A\n=== B\n== C")

  def test_leaves_text_without_a_heading_as_it_is = assert_equal "Tea.\n", topped("Tea.")

  def test_puts_a_title_above_every_heading = assert_equal "# Tea\n\n## A\n\n### B\n", titled("= A\n== B")

  def test_moves_a_heading_inside_a_list_or_a_quotation = assert_equal "# Tea\n\n- ## A\n\n> ## B\n", titled("* = A\n\n>>>\n  = B")

  def test_walks_no_block_that_can_t_have_a_heading_inside = assert_equal [%i[paragraph]], blocks("Hot tea.").map { |block| RDoculous::MarkdownFiles::Headings.opened(block).map(&:type) }

  def test_puts_no_heading_below_the_sixth_level = assert_equal "# Tea\n\n###### A\n\n###### B\n", titled("===== A\n====== B")

  private def topped(text) = Markup.written(blocks(text).tap { RDoculous::MarkdownFiles::Headings.new(blocks: it).top })

  private def titled(text) = Markup.written(RDoculous::MarkdownFiles::Outline.titled("Tea", blocks(text)))

  private def blocks(text) = Markup.prose.blocks([RDoc::Markup::Parser.parse(text)])
end

class MarkdownCounterpartTest < Minitest::Test
  def test_leads_to_the_markdown_file_of_a_page_with_its_query_and_fragment = assert_equal %w[../Teapot.md Teapot.md?a=1 ../Teapot.md#b.html], [of("../Teapot.html"), of("Teapot.html?a=1", page: "index.html"), of("../Teapot.html#b.html")]

  def test_leads_to_a_file_that_isn_t_a_page_as_the_page_does = assert_equal %w[demo.html ../a.png], %w[demo.html ../a.png].map { of(it) }

  def test_leads_off_the_version_as_the_page_does = assert_equal %w[https://example.com/Teapot.html /Teapot.html ../../Teapot.html], %w[https://example.com/Teapot.html /Teapot.html ../../Teapot.html].map { of(it) }

  def test_leads_within_the_page_by_a_fragment_alone = assert_equal "#start.html", of("#start.html")

  def test_gives_the_path_of_a_page_s_markdown_file = assert_equal "doc/guide_md.md", RDoculous::MarkdownFiles::Counterpart.path("doc/guide_md.html")

  private def of(url, page: "doc/guide_md.html") = Destinations.to(Markup::PAGES).from(page).of(url)
end
