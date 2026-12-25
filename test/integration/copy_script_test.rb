# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "cgi/escape"
require "commonmarker"
require_relative "../test_helper"

# No test runs the site's scripts, but Ruby can read the pattern that
# rdoculous.js finds links with, which is the part of copying a page that a
# release of commonmarker could break.
class CopyScriptTest < Minitest::Test
  PATTERN = Regexp.new(File.read(RDoculous::Theme::SCRIPT)[%r{const PARTS = /(.+)/gi;}, 1], Regexp::IGNORECASE)

  MARKDOWN = <<~'MARKDOWN'
    # A [heading](heading.md)

    [One](one.md#start), [two](<two (2).md> "A (title)"), [`three`](three.md), and [four \] \(](four\).md).

    Text such as \[this](not-a-link.md), \`[five](five.md)\`, and \\[six](six.md).

    Code such as `[a](a.md)`, ``a ` tick [b](b.md)``, and `` `[c](c.md)` ``.

    ```markdown
    [d](d.md) and `one tick
    ```

    ````markdown
    ```
    [e](e.md)
    ```
    ````

    > - [seven](seven.md)
    >
    >   ```markdown
    >   [f](f.md)
    >   ```
    > - ![eight](eight.png)

    | [Nine](nine.md) | `[g](g.md)` |
    | - | - |
    | [ten](ten.md) | <https://example.com/eleven> |

    A <kbd title="[h](h.md)">key</kbd> before [twelve](https://example.com/twelve?a=1&b=2), [thirteen][13], and [fourteen]().

    [13]: ../thirteen.md
  MARKDOWN

  def test_finds_the_url_of_each_link_in_what_commonmarker_writes = assert_equal links(written), found(written)

  def test_finds_links_in_the_markdown_that_the_test_reads = assert_includes links(written), "two%20(2).md"

  def test_finds_each_tag_whole = assert_equal ["<kbd title=\"[h](h.md)\">", "<https://example.com/eleven>"].sort, written.gsub(PATTERN).select { it.start_with?("<") }.sort

  private def written = RDoculous::MarkdownFiles::Manuscript.new(blocks: Commonmarker.parse(MARKDOWN, options: RDoculous::GitHubMarkdown::OPTIONS).to_a).text

  private def links(markdown) = Commonmarker.parse(markdown, options: RDoculous::GitHubMarkdown::OPTIONS).walk.select { %i[link image].include?(it.type) }.map(&:url) - ["https://example.com/eleven"]

  private def found(markdown) = markdown.gsub(PATTERN).filter_map { Regexp.last_match[:url]&.then { CGI.unescapeHTML(it.gsub(/\\(.)/, '\1')) } }
end
