# frozen_string_literal: true

require_relative "test_helper"

class SanitizerTest < Minitest::Test
  # Every feature of GitHub's Markdown whose HTML commonmarker writes with
  # elements and attributes of its own.
  FEATURES = <<~MARKDOWN
    # Title

    > [!NOTE]
    > A note.

    > [!TIP]
    > A tip.

    > [!IMPORTANT]
    > Important.

    > [!WARNING]
    > A warning.

    > [!CAUTION]
    > Caution.

    A claim.[^1]

    - [x] Done
    - [ ] To do

    Inline $x^2$ and $`y`$.

    $$
    \\sum i
    $$

    ```math
    x
    ```

    | a | b |
    | - | :-: |
    | 1 | 2 |

    [^1]: The source.
  MARKDOWN

  def test_keeps_all_that_commonmarker_writes
    html = RDoculous::GitHubMarkdown::CONVERTER.to_html(RDoculous::GitHubMarkdown::CONVERTER.parse(FEATURES))

    assert_equal html, clean(html)
  end

  def test_keeps_details_open_with_its_summary = assert_equal "<details open><summary>More</summary></details>", clean("<details open><summary>More</summary></details>")

  def test_keeps_a_picture_s_sources = assert_equal %(<picture><source srcset="dark.png"><img src="./light.png" alt="Logo"></picture>), clean(%(<picture><source srcset="dark.png"><img src="light.png" alt="Logo"></picture>))

  def test_keeps_a_link_to_a_file_beside_the_page = assert_equal %(<a href="./tour_md.html?plain=1">The tour</a>), clean(%(<a href="tour_md.html?plain=1">The tour</a>))

  def test_keeps_the_source_of_an_image_beside_the_page = assert_equal %(<img src="./logo.png" longdesc="./logo.txt">), clean(%(<img src="logo.png" longdesc="logo.txt">))

  def test_keeps_the_source_of_a_quote_beside_the_page = assert_equal %(<q cite="./source.html">Quote</q>), clean(%(<q cite="source.html">Quote</q>))

  def test_leaves_a_link_with_a_folder_as_it_is = assert_equal %(<a href="tour/start_md.html">The tour</a>), clean(%(<a href="tour/start_md.html">The tour</a>))

  def test_leaves_a_link_to_a_place_on_the_page_as_it_is = assert_equal %(<a href="#top">Top</a>), clean(%(<a href="#top">Top</a>))

  def test_leaves_a_link_to_another_host_as_it_is = assert_equal %(<a href="https://example.com">Elsewhere</a>), clean(%(<a href="https://example.com">Elsewhere</a>))

  def test_leaves_an_empty_link_as_it_is = assert_equal %(<a href="">Here</a>), clean(%(<a href="">Here</a>))

  def test_removes_a_script_with_its_text = assert_equal "<p>Text.</p>", clean("<script>steal()</script><p>Text.</p>")

  def test_removes_a_frame = assert_equal "", clean(%(<iframe src="https://example.com"></iframe>))

  def test_removes_a_style_and_a_handler = assert_equal "<p>Text.</p>", clean(%(<p style="color: red" onclick="steal()">Text.</p>))

  def test_removes_a_class_of_the_project_s_own = assert_equal "<div>Text.</div>", clean(%(<div class="rdoculous-versions">Text.</div>))

  def test_keeps_only_the_classes_commonmarker_writes = assert_equal %(<div class="markdown-alert">Text.</div>), clean(%(<div class="markdown-alert hero">Text.</div>))

  def test_removes_a_class_from_an_element_commonmarker_gives_none = assert_equal "<span>Text.</span>", clean(%(<span class="anchor">Text.</span>))

  def test_removes_a_data_attribute_commonmarker_doesn_t_write = assert_equal "<div>Text.</div>", clean(%(<div data-x="1">Text.</div>))

  def test_removes_a_field_of_the_project_s_own = assert_equal "<p>Name </p>", clean(%(<p>Name <input type="text" name="q"></p>))

  def test_removes_a_checkbox_that_isn_t_disabled = assert_equal "<p>Done </p>", clean(%(<p>Done <input type="checkbox"></p>))

  def test_removes_a_link_to_javascript = assert_equal "<a>Click</a>", clean(%(<a href="javascript:steal()">Click</a>))

  private def clean(html) = RDoculous::GitHubMarkdown::Sanitizer.new.clean(html)
end
