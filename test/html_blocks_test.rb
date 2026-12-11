# frozen_string_literal: true

require_relative "test_helper"

class HtmlBlocksTest < Minitest::Test
  def test_parses_the_markdown_inside_a_details_block
    html = to_html(<<~MARKDOWN)
      <details open>
      <summary><strong>macOS</strong></summary>

      ```sh
      ls
      ```

      </details>
    MARKDOWN

    assert_equal "<details open>\n<summary><strong>macOS</strong></summary>\n<pre class=\"sh\">ls</pre>\n</details>", html
  end

  def test_parses_the_markdown_inside_a_div_as_github_does
    html = to_html("<div>\n\n**bold**\n\n</div>\n")

    assert_includes html, "<strong>bold</strong>"
  end

  def test_leaves_a_tag_inside_a_code_fence_as_code
    html = to_html("```html\n<details>\n```\n")

    assert_includes html, "&lt;details&gt;"
  end

  def test_ends_a_block_at_the_end_of_the_markdown_when_no_blank_line_follows_it
    html = to_html("<div>text")

    assert_equal "<div>text", html
  end

  def test_leaves_the_tags_out_when_the_html_extension_is_off
    html = to_html("<div>\n\n**bold**\n\n</div>\n", RDoc::Markdown.new([]))

    refute_includes html, "div"
    assert_includes html, "<strong>bold</strong>"
  end

  def test_leaves_a_block_that_starts_with_another_tag_to_rdoc
    html = to_html("<span>inline</span> text\n")

    assert_match(/\A\s*<p>/, html)
  end

  private def to_html(markdown, parser = RDoc::Markdown.new) = RDoc::Markup::ToHtml.new.convert(parser.parse(markdown))
end
