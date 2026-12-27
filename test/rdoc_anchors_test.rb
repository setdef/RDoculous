# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class RDocAnchorsTest < Minitest::Test
  # The Markdown of files, some with headings that RDoc and GitHub read
  # differently.
  TEXTS = [
    "# Shop\n\n## Set up\n\n## Set up\n",
    "## `max_width` & *what's* here?\n\nSet up\nit all\n---\n",
    "## Q&A\n\n## C#\n\n## a~b ~~c~~\n",
    "## [1.0.0] - 2026-01-01\n\n[1.0.0]: https://example.com\n",
    "## :tada: Café\n\n> ## \\Cart\n\n- ### In a list\n",
    "##\n\n## A heading after an empty one\n",
    "## ![Logo](logo.png) Shop\n\n## <a name=\"old\"></a><code>add</code>\n",
  ].freeze

  def test_puts_rdoc_s_ids_right_before_a_heading = assert_includes page("Text.\n\n## Set up\n"), %(<p>Text.</p>\n<a id="label-Set+up" name="set-up" class="legacy-anchor"></a>\n<h2 id="user-content-set-up">)

  def test_gives_each_heading_the_ids_that_rdoc_gives_it = TEXTS.each { assert_equal rdoc_ids(it), ids(page(it)) }

  def test_gives_a_heading_that_rdoc_finds_no_name_for_its_older_id_alone = assert_includes page("## 日本語\n"), %(<a id="label-E6-97-A5-E6-9C-AC-E8-AA-9E" class="legacy-anchor"></a>)

  def test_leaves_the_markdown_a_page_s_file_has_as_written = refute_includes document("## Set up\n").written.root.to_commonmark(options: {}), "legacy-anchor"

  private def page(text) = file(text).description

  private def document(text) = file(text).comment.parse

  private def ids(html) = html.scan(/<a id="([^"]*)"(?: name="([^"]*)")? class="legacy-anchor">/).map(&:compact)

  # RDoc writes a heading's older id in a span before the heading.
  private def rdoc_ids(text) = RDoc::Markup::ToHtml.new.convert(RDoc::Markdown.parse(text)).scan(%r{<span id="([^"]*)" class="legacy-anchor"></span>\s*<h\d id="([^"]*)">})

  private def file(text)
    options = RDoc::Options.new
    store = RDoc::Store.new(options)
    RDoc::Parser.for(store.add_file("/version/doc/guide.md", relative_name: "doc/guide.md"), text, options, RDoc::Stats.new(store, 1, 0)).scan
  end
end
