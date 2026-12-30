# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/live_html"
require_relative "support/markup"
require_relative "support/parts"

class MarkdownGuideTest < Minitest::Test
  ATTACHMENT = "https://github.com/user-attachments/assets/6f7a1ed3-2f5e-4a7c-9f39-0c6e2f0d1a2b"

  PAGES = Set["index.html", "doc/guide_md.html", "doc/tour_md.html"]

  def test_writes_each_of_github_s_features_as_it_was = [
    "# A *title* :tada:\n",
    "> [!NOTE]\n> An alert with `code` and $x_1$.\n",
    "```math\n\\frac{1}{2}\n```\n",
    "```mermaid\ngraph TD; A-->B\n```\n",
    "- [x] done\n- [ ] ~~todo~~\n",
    "| a | b |\n| --- | --: |\n| x \\| y | `c` |\n",
    "A claim[^1].\n\n[^1]:\n    The source.\n",
    "<https://example.com/a_b>\n",
    "<#{ATTACHMENT}>\n",
  ].each { assert_equal it, markdown(it) }

  def test_keeps_the_language_and_the_lines_of_code = assert_equal "```ruby title=a\nif a\n\n  b  = 1\nend\n```\n", markdown("```ruby title=a\nif a\n\n  b  = 1\nend\n```\n")

  def test_puts_indented_code_between_fences = assert_equal "```\na\n  b\n```\n", markdown("    a\n      b\n")

  def test_writes_front_matter_as_yaml = assert_equal "```yaml\nstatus: accepted\ndate: 2026-12-17\ntags: [a, 'b']\n```\n\nText.\n", markdown("---\nstatus: accepted\ndate: 2026-12-17\ntags: [a, 'b']\n---\n\nText.\n")

  def test_leaves_out_a_comment_in_front_matter = refute_includes markdown("---\nstatus: accepted # secret\n---\n"), "secret"

  def test_keeps_a_long_value_of_front_matter_on_its_line = assert_includes markdown("---\nsummary: #{'word ' * 40}end\n---\n"), "summary: #{'word ' * 40}end\n"

  def test_writes_front_matter_that_isn_t_a_mapping_as_its_text = assert_equal "```yaml\n- a\n- b\n```\n", markdown("---\n- a\n- b\n---\n")

  def test_writes_nothing_of_empty_front_matter = assert_equal "Text.\n", markdown("---\n\n---\n\nText.\n")

  def test_leads_a_link_to_a_file_to_the_markdown_file_of_its_page = assert_equal "[The tour](tour_md.md#start) and [the README](../index.md)\n", markdown("[The tour](tour.md#start) and [the README][r]\n\n[r]: ../README.md\n")

  def test_leads_a_link_out_of_the_project_to_the_host = assert_equal(
    %([How](https://example.com/CONTRIBUTING.md#tests) <a href="https://example.com/CONTRIBUTING.md">to</a>\n),
    written(%([How](../../../CONTRIBUTING.md#tests) <a href="../../../CONTRIBUTING.md">to</a>\n), store(Parts.gem("/CONTRIBUTING.md")))
  )

  def test_leaves_a_link_within_the_page_as_it_was = assert_equal "[Below](#start)\n\n# Start\n", markdown("[Below](#start)\n\n# Start\n")

  def test_leads_a_link_to_a_file_without_a_page_to_the_file = assert_equal "[Prices](../data/prices.csv)\n", markdown("[Prices](/data/prices.csv)\n")

  def test_leads_an_image_from_the_page = assert_equal "![A chart](../images/chart.png)\n", markdown("![A chart](/images/chart.png)\n")

  def test_keeps_the_text_of_a_link_that_the_page_leaves_out = [
    "[*Tea*](javascript:alert(1))\n",
    "[Tea](data:text/html,x)\n",
    "[Tea](file:///tea)\n",
    "[Tea](ftp://example.com/tea)\n",
    "[Tea][r]\n\n[r]: javascript:alert(1)\n",
  ].each { assert_equal "#{it[/\[(.*?)\]/, 1]}\n", markdown(it), it }

  def test_writes_a_bare_address_that_the_page_leaves_out_as_text = assert_equal "javascript:alert(1)\n", markdown("<javascript:alert(1)>\n")

  def test_keeps_the_image_of_a_link_that_the_page_leaves_out = assert_equal "![Tea](tea.png)\n", markdown("[![Tea](tea.png)](javascript:alert(1))\n")

  def test_keeps_links_to_web_and_mail_addresses = assert_equal "[a](https://example.com) [b](mailto:tea@example.com) <http://example.com> [c](#tea)\n", markdown("[a](https://example.com) [b](mailto:tea@example.com) <http://example.com> [c](#tea)\n")

  # The cleaning takes away the tag that kept each of these from being Markdown.
  def test_writes_no_link_that_runs_a_script_of_the_text_of_raw_html = [
    "<form>\n[Tea](javascript:alert(1))\n",
    "<form>\n<javascript:alert(1)>\n",
    "<form>\n[Tea]\n\n<form>\n[Tea]: javascript:alert(1)\n",
  ].each { assert_empty LiveHtml.in(Commonmarker.to_html(markdown(it), options: RDoculous::GitHubMarkdown::OPTIONS)), it }

  def test_keeps_raw_html = assert_equal "<details>\n<summary>More</summary>\n\nHidden *until* open.\n\n</details>\n", markdown("<details>\n<summary>More</summary>\n\nHidden *until* open.\n\n</details>\n")

  def test_leads_the_urls_of_raw_html_as_the_page_does = assert_equal %(See <a href="./tour_md.md" id="tour">the tour</a> <img src="../a.png">.\n), markdown(%(See <a href="tour_md.html" id="tour">the tour</a> <img src="/a.png">.\n))

  def test_leads_a_link_in_raw_html_to_the_markdown_file_of_its_page = assert_equal %(<a href="tour_md.md#start">Tour</a>\n), markdown(%(<a href="tour.md#start">Tour</a>\n))

  def test_notes_the_files_that_raw_html_leads_to = assert_equal %w[data/prices.csv images/chart.png], store.tap { written(%(<a href="/data/prices.csv"><img src="/images/chart.png"></a>\n), it) }.linked_files.sort

  def test_leaves_out_a_comment = assert_equal "One.\n\nTwo.\n", markdown("One.\n\n<!-- secret -->\n\nTwo<!-- secret -->.\n")

  def test_leaves_out_what_a_script_in_a_line_holds = assert_equal "One  two.\n", markdown("One <script>secret(*x*)</script> two.\n")

  def test_leaves_out_what_an_element_hides_across_blocks = assert_equal "One.\n\nTwo.\n", markdown("One.\n\n<noframes>\n\nSecret *text*.\n\n- secret\n\n</noframes>\n\nTwo.\n")

  def test_shows_what_comes_before_a_hidden_element_and_after_it = assert_equal "<b>One</b>\n\n<b>Two</b>\n", markdown("<b>One</b><svg>\n\nSecret.\n\n</svg><b>Two</b>\n")

  def test_keeps_no_video_but_an_attachment_on_github = assert_equal "Tea.\n", markdown(%(<video src="https://example.com/tea.mp4">Tea.</video>\n))

  def test_keeps_a_video_that_is_an_attachment_on_github = assert_equal %(<video src="#{ATTACHMENT}" controls="" muted="">Tea.</video>\n), markdown(%(<video src="#{ATTACHMENT}">Tea.</video>\n))

  def test_names_the_file_whose_html_a_browser_could_read_in_more_than_one_way = assert_match(%r{\Adoc/guide\.md has HTML}, assert_raises(RDoculous::Error) { markdown("<frameset>\n<script>x</script>\n") }.message)

  private def markdown(text) = written(text, store)

  private def written(text, store) = Markup.written(guide(store.add_file("doc/guide.md", parser: RDoc::Parser::Simple), text).blocks)

  private def store(part = Parts.docs)
    options = RDoc::Options.new.tap { it.place(part) }
    options.main_page = "README.md"
    RDoc::Store.new(options).tap { |store| %w[README.md doc/tour.md].each { store.add_file(it, parser: RDoc::Parser::Simple) } }
  end

  private def guide(file, text)
    document = RDoculous::GitHubMarkdown::Choice::MARKDOWN.document(text, file: "doc/guide.md")
    RDoculous::MarkdownFiles::Guide.of(document, file, Destinations.to(PAGES).from("doc/guide_md.html"))
  end
end

class MarkdownVisibleHtmlTest < Minitest::Test
  # Cleaning reads the HTML again, and a page asks about each of its texts.
  Recorder = Data.define(:cleaned) do
    def clean(html, **) = html.tap { cleaned << it }
  end

  def test_cleans_nothing_to_tell_that_text_shows_before_any_raw_html = assert_empty cleaned_to_tell(html)

  def test_cleans_nothing_to_tell_that_text_shows_after_an_element_that_ended = assert_empty cleaned_to_tell(html.tap { it.read("<b>One</b>") })

  private def html = RDoculous::MarkdownFiles::VisibleHtml.new(recorder)

  private def recorder = @recorder ||= Recorder.new([])

  private def cleaned_to_tell(html)
    recorder.cleaned.clear

    refute_predicate html, :hides?
    recorder.cleaned
  end
end
