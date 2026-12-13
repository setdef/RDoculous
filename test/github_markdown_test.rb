# frozen_string_literal: true

require_relative "test_helper"

class GitHubMarkdownTest < Minitest::Test
  # A sanitizer that marks what it was given, so a test sees that the page
  # went through it.
  class Marking
    def clean(html, page:) = "<!-- cleaned -->#{html}"
  end

  # A sanitizer that counts the pages it cleans, which is the number of times
  # the page was rendered.
  class Counting
    attr_reader :cleaned

    def initialize = @cleaned = 0

    def clean(html, page:) = html.tap { @cleaned += 1 }
  end

  def test_renders_raw_html_as_written = assert_includes html("<details open>\n<summary>More</summary>\n\nText.\n\n</details>\n"), "<details open>\n<summary>More</summary>\n<p>Text.</p>\n</details>"

  def test_hands_the_page_to_the_sanitizer = assert html("Text.\n").start_with?("<!-- cleaned --><p>Text.</p>")

  def test_renders_an_alert = assert_includes html("> [!WARNING]\n> Careful.\n"), %(<div class="markdown-alert markdown-alert-warning">\n<p class="markdown-alert-title">Warning</p>)

  def test_renders_a_footnote = assert_includes html("A claim.[^1]\n\n[^1]: The source.\n"), %(<section class="footnotes" data-footnotes>)

  def test_renders_a_task_list = assert_includes html("- [x] Done\n"), %(<li><input type="checkbox" checked="" disabled="" /> Done</li>)

  def test_renders_a_table = assert_includes html("| a |\n| - |\n| 1 |\n"), "<td>1</td>"

  def test_renders_a_strikethrough = assert_includes html("~~gone~~\n"), "<del>gone</del>"

  def test_links_a_bare_url = assert_includes html("See www.example.com.\n"), %(<a href="http://www.example.com">www.example.com</a>)

  def test_renders_an_emoji_shortcode = assert_includes html(":tada:\n"), "<p>🎉</p>"

  def test_marks_inline_math = assert_includes html("$x^2$\n"), %(<span data-math-style="inline">x^2</span>)

  def test_marks_math_in_backticks = assert_includes html("$`y`$\n"), %(<code data-math-style="inline">y</code>)

  def test_marks_a_block_of_math = assert_includes html("$$\nx\n$$\n"), %(<div data-math-style="display">)

  def test_names_a_code_block_s_language_as_github_does = assert_includes html("```json\n{}\n```\n"), %(lang="json")

  def test_colors_a_block_of_another_language_by_the_scopes_of_its_grammar = assert_includes html("```json\n{\"a\": 1}\n```\n"), %(<span class="hl-string hl-quoted hl-double hl-json">)

  def test_prefixes_the_class_of_a_highlighted_block_s_pre = assert_includes html("```json\n{}\n```\n"), %(<pre class="hl-syntax-highlighting" lang="json">)

  def test_writes_no_style_into_a_block_of_another_language = refute_includes html("```json\n{}\n```\n"), "style="

  def test_escapes_the_text_of_a_block_of_another_language = assert_includes html("```html\n<b>x</b>\n```\n"), "&lt;"

  def test_colors_a_block_by_its_first_word_in_capitals = assert_includes html("```JSON title=a\n{}\n```\n"), "hl-json"

  def test_highlights_a_ruby_block_as_rdoc_does = assert_includes html("```ruby\nputs 1\n```\n"), %(<pre lang="ruby"><code><span class="ruby-identifier">puts</span> <span class="ruby-value">1</span>\n</code></pre>)

  def test_highlights_a_block_by_each_name_linguist_gives_ruby = %w[ruby jruby macruby rake rb rbx].each { assert_includes html("```#{it}\nputs 1\n```\n"), %(<pre lang="#{it}"><code><span class="ruby-identifier">puts</span>) }

  def test_highlights_a_block_whose_language_is_in_capitals = assert_includes html("```Ruby\nputs 1\n```\n"), %(<pre lang="ruby"><code><span class="ruby-identifier">puts</span>)

  def test_highlights_a_block_whose_info_string_has_more_words = assert_includes html("```ruby title=a\nputs 1\n```\n"), %(<pre lang="ruby"><code><span class="ruby-identifier">puts</span>)

  def test_escapes_the_text_of_a_highlighted_block = assert_includes html("```ruby\nx = \"<b>\"\n```\n"), "&lt;b&gt;"

  def test_highlights_ruby_that_does_not_parse = assert_includes html("```ruby\nputs(\n```\n"), %(<span class="ruby-identifier">puts</span>)

  def test_leaves_a_mermaid_block_as_its_source_for_the_page_to_draw = assert_includes html("```mermaid\ngraph TD; A-->B\n```\n"), %(<pre lang="mermaid"><code>graph TD; A--&gt;B\n</code></pre>)

  def test_leaves_a_mermaid_block_whose_language_is_in_capitals_as_its_source = assert_includes html("```Mermaid\ngraph TD; A-->B\n```\n"), %(<pre lang="Mermaid"><code>graph TD; A--&gt;B\n</code></pre>)

  def test_leaves_a_block_without_a_language_as_it_is = assert_includes html("```\nputs 1\n```\n"), "<pre><code>puts 1\n</code></pre>"

  def test_leaves_a_block_whose_info_string_is_blank_as_it_is = assert_includes html("```   \nputs 1\n```\n"), "<pre><code>puts 1\n</code></pre>"

  def test_leaves_an_indented_block_as_it_is = assert_includes html("    puts 1\n"), "<pre><code>puts 1\n</code></pre>"

  def test_highlights_each_ruby_block_of_a_page = assert_equal 2, html("```ruby\na\n```\n\nText.\n\n```ruby\nb\n```\n").scan("ruby-identifier").size

  def test_nests_no_strong_emphasis_in_another_as_github_does = assert_includes html("****a****\n"), "<p><strong>a</strong></p>"

  def test_gives_a_heading_github_s_id = assert_includes html("## Hello, World! snake_case_here\n"), %(<h2 id="user-content-hello-world-snake_case_here">)

  def test_numbers_a_repeated_heading_s_id = assert_includes html("# Same\n\n# Same\n"), %(<h1 id="user-content-same-1">)

  def test_links_a_heading_s_anchor_to_its_id = assert_includes html("## Install\n"), %(<a href="#user-content-install")

  def test_prefixes_the_id_of_the_heading_that_shares_aliki_s = assert_includes html("## Table of contents\n"), %(<h2 id="user-content-table-of-contents">)

  def test_anchors_a_fragment_that_names_a_heading = assert_equal "user-content-hello", document("# Hello\n").anchor("hello")

  def test_anchors_a_percent_encoded_fragment_that_names_a_heading = assert_equal "user-content-caf%C3%A9", document("# Café\n").anchor("caf%C3%A9")

  def test_renders_a_page_once_to_find_its_ids_for_all_the_links_to_it = Counting.new.then { |sanitizer|
    page = RDoculous::GitHubMarkdown.new(sanitizer:).document("# Hello\n")
    3.times { page.anchor("hello") }

    assert_equal 1, sanitizer.cleaned
  }

  def test_leaves_a_fragment_that_isn_t_percent_encoded_text_as_written = assert_equal "%zz", document("# Hello\n").anchor("%zz")

  def test_leaves_a_fragment_that_names_no_heading = assert_equal "hello", document("Hello\n").anchor("hello")

  def test_titles_the_page_with_its_first_heading_s_text = assert_equal "The guide tour", document("Intro.\n\n## The `guide` *tour*\n\n# Later\n").title

  def test_escapes_the_title = assert_equal "Q &amp; A", document("# Q & A\n").title

  def test_titles_a_page_without_a_heading_with_nil = assert_nil document("Text.\n").title

  def test_keeps_an_emoji_in_the_title = assert_equal "🎉 Done", document("# :tada: Done\n").title

  def test_keeps_math_in_the_title = assert_equal "Area of x^2", document("# Area of $x^2$\n").title

  def test_keeps_an_image_s_alt_text_in_a_heading = assert_equal "The logo", document("# The ![logo](logo.png)\n").title

  def test_collects_each_heading_s_level_and_text = assert_equal [[1, "One"], [3, "Three"]], document("# One\n\n### Three\n").headings.map { [it.level, it.text] }

  def test_snips_the_first_paragraph = assert_equal "First line second line", document("# Title\n\nFirst line\nsecond line\n\nLater.\n").snippet

  def test_snips_across_a_hard_break = assert_equal "A b", document("A\\\nb\n").snippet

  def test_escapes_the_snippet = assert_equal "A &lt;tag&gt;", document("A `<tag>`\n").snippet

  def test_snips_a_page_without_a_paragraph_as_nothing = assert_equal "", document("# Title\n").snippet

  def test_keeps_a_snippet_of_the_limit_whole = assert_equal "a" * 100, document("#{'a' * 100}\n").snippet

  def test_cuts_a_longer_snippet_at_the_limit = assert_equal "#{'a' * 100}…", document("#{'a' * 101}\n").snippet

  def test_parses_a_shared_text_once = markdown.then { assert_same it.shared("# A\n"), it.shared("# A\n") }

  def test_parses_another_shared_text_apart = markdown.then { refute_same it.shared("# A\n"), it.shared("# B\n") }

  def test_gives_a_file_the_document_that_was_shared = markdown.then { assert_same it.shared("# A\n"), it.document("# A\n") }

  def test_holds_no_document_that_was_not_shared = markdown.tap { it.document("# A\n") }.then { assert_empty it.documents }

  def test_lets_go_of_what_it_shared = markdown.tap { it.shared("# A\n") }.tap(&:forget).then { assert_empty it.documents }

  def test_reads_a_file_s_bytes_as_utf_8 = assert_equal "Café", document("# Café\n".b).title

  def test_reads_a_byte_that_isn_t_utf_8_as_a_replacement = assert_equal "Caf\uFFFD", document("# Caf\xE9\n".b).title

  private def markdown = RDoculous::GitHubMarkdown.new(sanitizer: Marking.new)

  private def document(text) = markdown.document(text)

  private def html(text) = document(text).html(page: "index.html")
end
