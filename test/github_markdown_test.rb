# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class GitHubMarkdownTest < Minitest::Test
  class Marking
    def clean(html) = "<!-- cleaned -->#{html}"
  end

  class Counting
    attr_reader :cleaned

    def initialize = @cleaned = 0

    def clean(html) = html.tap { @cleaned += 1 }
  end

  def test_renders_raw_html_as_written = assert_includes html("<details open>\n<summary>More</summary>\n\nText.\n\n</details>\n"), "<details open>\n<summary>More</summary>\n<p>Text.</p>\n</details>"

  def test_hands_the_page_to_the_sanitizer = assert html("Text.\n").start_with?("<!-- cleaned --><p>Text.</p>")

  def test_renders_an_alert = assert_includes html("> [!WARNING]\n> Careful.\n"), %(<div class="markdown-alert markdown-alert-warning">\n<p class="markdown-alert-title">Warning</p>)

  def test_renders_a_footnote = assert_includes html("A claim.[^1]\n\n[^1]: The source.\n"), %(<section class="footnotes" data-footnotes>)

  def test_renders_a_task_list = assert_includes html("- [x] Done\n"), %(<li class="task-list-item"><input type="checkbox" class="task-list-item-checkbox" checked="" disabled="" /> Done</li>)

  def test_puts_the_checkbox_of_a_task_between_blank_lines_in_its_paragraph
    shown = html("- [ ] Brew\n\n- [x] Warm\n")

    assert_includes shown, %(<li>\n<p><input type="checkbox" class="task-list-item-checkbox" disabled="" /> Brew</p>\n</li>)
    assert_includes shown, %(<li>\n<p><input type="checkbox" class="task-list-item-checkbox" checked="" disabled="" /> Warm</p>\n</li>)
  end

  def test_puts_the_checkbox_of_a_task_in_the_first_of_its_paragraphs = assert_includes html("- [ ] Brew\n\n  Steep.\n"), %(<li>\n<p><input type="checkbox" class="task-list-item-checkbox" disabled="" /> Brew</p>\n<p>Steep.</p>\n</li>)

  def test_puts_the_checkbox_of_each_task_within_a_task_in_its_paragraph
    shown = html("- [ ] Brew\n\n  - [x] Boil\n\n  - [ ] Pour\n\n- [ ] Drink\n")

    assert_equal 4, shown.scan("<p><input").size
  end

  def test_leaves_the_checkbox_of_a_task_before_a_block_that_is_no_paragraph = assert_includes html("- [ ]\n\n      code\n\n- [ ] Brew\n"), %(<li class="task-list-item"><input type="checkbox" class="task-list-item-checkbox" disabled="" /> \n<pre>)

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
    page = RDoculous::GitHubMarkdown.new(sanitizer:).document("# Hello\n", file: "README.md")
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

  def test_joins_the_lines_of_a_title_with_a_space = assert_equal "Two lines", document("Two\nlines\n===\n").title

  def test_joins_the_lines_of_a_title_after_a_hard_break_with_a_space = assert_equal "Hard break", document("Hard\\\nbreak\n===\n").title

  def test_collects_each_heading_s_level_and_text = assert_equal [[1, "One"], [3, "Three"]], document("# One\n\n### Three\n").headings.map { [it.level, it.text] }

  def test_reads_a_file_s_bytes_as_utf_8 = assert_equal "Café", document("# Café\n".b).title

  def test_reads_a_byte_that_isn_t_utf_8_as_a_replacement = assert_equal "Caf\uFFFD", document("# Caf\xE9\n".b).title

  FRONT_MATTER = "---\nstatus: accepted\ndate: 2026-12-17\n---\n\n# Use a kettle\n"

  def test_shows_front_matter_as_a_row_for_each_key = assert_includes html(FRONT_MATTER), "<tr><th>status</th><td>accepted</td></tr><tr><th>date</th><td>2026-12-17</td></tr>"

  def test_shows_no_heading_for_front_matter = assert_equal ["Use a kettle"], document(FRONT_MATTER).headings.map(&:html)

  def test_titles_a_page_with_front_matter_by_its_first_heading = assert_equal "Use a kettle", document(FRONT_MATTER).title

  def test_shows_a_list_in_front_matter_as_a_row_of_cells = assert_includes html("---\ntags:\n  - a\n  - b\n---\n"), "<tr><th>tags</th><td><table><tbody><tr><td>a</td><td>b</td></tr></tbody></table></td></tr>"

  def test_shows_a_mapping_in_front_matter_as_a_table_of_its_own = assert_includes html("---\nowner:\n  name: Ada\n---\n"), "<tr><th>owner</th><td><table><tbody><tr><th>name</th><td>Ada</td></tr></tbody></table></td></tr>"

  def test_escapes_front_matter = assert_includes html("---\ntitle: <b>&</b>\n---\n"), "<td>&lt;b&gt;&amp;&lt;/b&gt;</td>"

  def test_shows_a_date_as_written = assert_includes html("---\nwhen: 2026-12-17 08:00:00 +01:00\n---\n"), "<td>2026-12-17 08:00:00 +01:00</td>"

  def test_shows_an_empty_value_as_an_empty_cell = assert_includes html("---\nsummary:\n---\n"), "<tr><th>summary</th><td></td></tr>"

  def test_shows_empty_front_matter_as_nothing = assert_equal "<!-- cleaned --><p>Text.</p>\n", html("---\n\n---\n\nText.\n")

  def test_shows_front_matter_that_isn_t_a_mapping_as_its_text = assert_includes html("---\n- a\n- b\n---\n"), "<pre><code>- a\n- b\n</code></pre>"

  def test_shows_front_matter_of_more_than_one_yaml_document_as_its_text = assert_includes html("---\na: 1\n--- {b: 2}\n---\n"), "<pre><code>a: 1\n--- {b: 2}\n</code></pre>"

  def test_shows_front_matter_of_a_comment_as_its_text = assert_includes html("---\n# draft\n---\n"), "<pre><code># draft\n</code></pre>"

  def test_shows_front_matter_that_isn_t_yaml_as_its_text = assert_includes html("---\na: [\n---\n"), "<pre><code>a: [\n</code></pre>"

  def test_shows_a_reference_in_front_matter_as_written = assert_includes html("---\na: &x 1\nb: *x\n---\n"), "<th>b</th><td>*x</td>"

  def test_shows_front_matter_with_windows_line_endings_as_a_table = assert_includes html("---\r\na: 1\r\n---\r\n"), "<tr><th>a</th><td>1</td></tr>"

  def test_leaves_a_thematic_break_that_doesn_t_open_the_file_alone = assert_includes html("Text.\n\n---\nkey: value\n---\n"), "<hr />"

  VIDEO = "https://github.com/user-attachments/assets/01234567-89ab-cdef-0123-456789abcdef"

  def self.player(text = VIDEO) = %(<video src="#{VIDEO}" controls muted><a href="#{VIDEO}">#{text}</a></video>)

  def test_shows_a_video_attachment_alone_in_a_paragraph_as_a_player = assert_includes html("#{VIDEO}\n"), self.class.player

  def test_shows_a_video_attachment_in_angle_brackets_as_a_player = assert_includes html("<#{VIDEO}>\n"), self.class.player

  def test_keeps_the_link_s_text_inside_the_player = assert_includes html("[The *demo*](#{VIDEO})\n"), self.class.player("The <em>demo</em>")

  def test_keeps_a_linked_image_inside_the_player = assert_includes html("[![Demo](thumbnail.png)](#{VIDEO})\n"), self.class.player(%(<img src="thumbnail.png" alt="Demo" />))

  def test_shows_a_video_in_a_block_quote_as_a_player = assert_includes html("> #{VIDEO}\n"), self.class.player

  def test_shows_a_video_in_an_alert_as_a_player = assert_includes html("> [!NOTE]\n> #{VIDEO}\n"), self.class.player

  def test_shows_a_video_in_a_loose_list_item_as_a_player = assert_includes html("- #{VIDEO}\n\n- Other\n"), self.class.player

  def test_shows_a_video_quoted_in_a_tight_list_item_as_a_player = assert_includes html("- > #{VIDEO}\n- Other\n"), self.class.player

  def test_shows_a_video_below_a_task_item_s_text_as_a_player = assert_includes html("- [ ] Watch:\n\n  #{VIDEO}\n"), self.class.player

  def test_shows_a_video_above_the_end_of_a_footnote_as_a_player = assert_includes html("A claim.[^1]\n\n[^1]: #{VIDEO}\n\n    The source.\n"), self.class.player

  def test_links_a_video_with_text_beside_it = refute_includes html("Watch #{VIDEO}\n"), "<video"

  def test_links_a_video_with_text_on_the_next_line = refute_includes html("#{VIDEO}\nA demo.\n"), "<video"

  def test_links_a_video_in_a_heading = refute_includes html("## #{VIDEO}\n"), "<video"

  def test_links_a_video_in_emphasis = refute_includes html("**[Demo](#{VIDEO})**\n"), "<video"

  def test_links_a_video_that_is_the_text_of_a_tight_list_item = refute_includes html("- #{VIDEO}\n- Other\n"), "<video"

  def test_links_a_video_that_is_the_text_of_a_tight_task_item = refute_includes html("- [x] #{VIDEO}\n"), "<video"

  def test_links_a_video_below_other_blocks_of_a_tight_task_item = refute_includes html("- [ ] Watch:\n  ```\n  x\n  ```\n  #{VIDEO}\n"), "<video"

  def test_links_a_video_beside_a_loose_task_item_s_checkbox = refute_includes html("- [x] #{VIDEO}\n\n- [ ] Other\n"), "<video"

  def test_links_a_video_beside_a_footnote_s_way_back = refute_includes html("A claim.[^1]\n\n[^1]: #{VIDEO}\n"), "<video"

  def test_shows_an_image_of_a_video_attachment_as_an_image = refute_includes html("![Demo](#{VIDEO})\n"), "<video"

  def test_links_an_attachment_whose_url_goes_on = %w[/ ?raw=1 #t=1 0].each { refute_includes html("#{VIDEO}#{it}\n"), "<video", it }

  NO_VIDEOS = [
    VIDEO.sub("https:", "http:"),
    VIDEO.sub("github.com", "example.com"),
    VIDEO.sub("assets", "files"),
    VIDEO.sub("abcdef", "ABCDEF"),
    VIDEO.delete_suffix("f"),
    "https://example.com/#{VIDEO}",
  ].freeze

  def test_links_a_url_that_is_no_attachment = NO_VIDEOS.each { refute_includes html("#{it}\n"), "<video", it }

  private def markdown = RDoculous::GitHubMarkdown.new(sanitizer: Marking.new)

  private def document(text) = markdown.document(text, file: "README.md")

  private def html(text) = document(text).html
end
