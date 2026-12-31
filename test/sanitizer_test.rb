# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class SanitizerTest < Minitest::Test
  # Every feature for which commonmarker writes elements or attributes of its
  # own.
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

  def test_keeps_a_srcset_whose_urls_github_keeps = [
    "https://example.com/dark.png",
    "http://example.com/dark.png",
    "https://example.com/dark.png 2x",
    "https://example.com/a.png 1x, https://example.com/b.png 2x",
    "images/a.png 1x, https://example.com/b.png 2x",
    "https://example.com/a.png 1x, images/b.png 2x",
    "https://example.com/a.png?x=1&amp;y=2",
  ].each { assert_equal %(<source srcset="#{it}">), clean(%(<source srcset="#{it}">)) }

  def test_keeps_each_url_of_a_srcset_beside_the_page = assert_equal %(<source srcset="./a.png 1x, https://example.com/b.png 2x, ./c.png 3x">), clean(%(<source srcset="a.png 1x, https://example.com/b.png 2x, c.png 3x">))

  def test_removes_a_srcset_of_another_scheme = %w[javascript:steal() data:image/png;base64,AA].each { assert_equal "<source>", clean(%(<source srcset="#{it}">)), it }

  def test_keeps_a_picture_s_sources = assert_equal %(<picture><source srcset="./dark.png"><img src="./light.png" alt="Logo"></picture>), clean(%(<picture><source srcset="dark.png"><img src="light.png" alt="Logo"></picture>))

  def test_keeps_a_link_to_a_file_beside_the_page = assert_equal %(<a href="./tour_md.html?plain=1">The tour</a>), clean(%(<a href="tour_md.html?plain=1">The tour</a>))

  def test_keeps_the_source_of_an_image_beside_the_page = assert_equal %(<img src="./logo.png" longdesc="./logo.txt">), clean(%(<img src="logo.png" longdesc="logo.txt">))

  def test_keeps_the_source_of_a_quote_beside_the_page = assert_equal %(<q cite="./source.html">Quote</q>), clean(%(<q cite="source.html">Quote</q>))

  def test_leaves_a_link_with_a_folder_as_it_is = assert_equal %(<a href="tour/start_md.html">The tour</a>), clean(%(<a href="tour/start_md.html">The tour</a>))

  def test_leaves_a_link_to_a_place_on_the_page_as_it_is = assert_equal %(<a href="#top">Top</a>), clean(%(<a href="#top">Top</a>))

  def test_leaves_a_link_to_another_host_as_it_is = assert_equal %(<a href="https://example.com">Elsewhere</a>), clean(%(<a href="https://example.com">Elsewhere</a>))

  def test_leaves_an_empty_link_as_it_is = assert_equal %(<a href="">Here</a>), clean(%(<a href="">Here</a>))

  def test_removes_a_script_with_its_text = assert_equal "<p>Text.</p>", clean("<script>steal()</script><p>Text.</p>")

  def test_cleans_html_so_that_cleaning_it_again_changes_nothing = "<svg/>\n<![CDATA[><b onclick='steal()'>Text.</b>".then { assert_equal clean(it), clean(clean(it)) }

  def test_removes_a_frame = assert_equal "", clean(%(<iframe src="https://example.com"></iframe>))

  VIDEO = "https://github.com/user-attachments/assets/01234567-89ab-cdef-0123-456789abcdef"

  def test_keeps_the_player_of_a_video_attachment = assert_equal %(<video src="#{VIDEO}" controls muted><a href="#{VIDEO}">Demo</a></video>), clean(%(<video src="#{VIDEO}" controls muted><a href="#{VIDEO}">Demo</a></video>))

  def test_gives_a_video_controls_and_no_sound_as_github_does_and_no_other_attribute_of_a_player = assert_equal %(<video src="#{VIDEO}" controls="" muted=""></video>), clean(%(<video src="#{VIDEO}" autoplay loop poster="https://example.com/a.png"></video>))

  def test_removes_a_video_of_another_source_and_keeps_what_it_holds = ["demo.mp4", "/demo.mp4", "https://example.com/demo.mp4", "javascript:steal()", "#{VIDEO}?x"].each do |src|
    assert_equal "Demo", clean(%(<video src="#{src}" controls>Demo</video>)), src
  end

  def test_removes_a_video_without_a_source_attribute = assert_equal "<source>Demo", clean(%(<video controls><source src="#{VIDEO}">Demo</video>))

  def test_removes_a_style_and_a_handler = assert_equal "<p>Text.</p>", clean(%(<p style="color: red" onclick="steal()">Text.</p>))

  def test_removes_a_class_of_the_project_s_own = assert_equal "<div>Text.</div>", clean(%(<div class="rdoculous-versions">Text.</div>))

  def test_keeps_only_the_classes_commonmarker_writes = assert_equal %(<div class="markdown-alert">Text.</div>), clean(%(<div class="markdown-alert hero">Text.</div>))

  def test_keeps_the_classes_that_color_ruby = assert_equal %(<pre lang="ruby"><code><span class="ruby-keyword">def</span></code></pre>), clean(%(<pre lang="ruby"><code><span class="ruby-keyword">def</span></code></pre>))

  def test_keeps_each_class_that_color_ruby = RDoculous::GitHubMarkdown::Colors::RUBY.each { assert_equal %(<span class="#{it}">x</span>), clean(%(<span class="#{it}">x</span>)) }

  def test_keeps_the_classes_of_the_scopes_that_color_a_block = assert_equal %(<pre class="hl-syntax-highlighting" lang="json"><code><span class="hl-string hl-quoted">x</span></code></pre>), clean(%(<pre class="hl-syntax-highlighting" lang="json"><code><span class="hl-string hl-quoted">x</span></code></pre>))

  def test_keeps_a_scope_class_once = assert_equal %(<span class="hl-a">x</span>), clean(%(<span class="hl-a hl-a">x</span>))

  def test_removes_a_class_that_only_starts_like_a_scope = assert_equal "<span>x</span>", clean(%(<span class="xhl-a hl-A hl- hl-a_b">x</span>))

  def test_removes_a_scope_class_from_an_element_that_is_no_pre_or_span = assert_equal "<div>x</div>", clean(%(<div class="hl-keyword">x</div>))

  def test_removes_a_class_from_a_span_that_does_not_color_ruby = assert_equal %(<span class="ruby-keyword">Text.</span>), clean(%(<span class="ruby-keyword hero">Text.</span>))

  def test_keeps_the_class_of_a_task_s_checkbox = assert_equal %(<input type="checkbox" class="task-list-item-checkbox" disabled>), clean(%(<input type="checkbox" class="task-list-item-checkbox hero" disabled>))

  def test_removes_a_class_from_an_element_commonmarker_gives_none = assert_equal "<span>Text.</span>", clean(%(<span class="anchor">Text.</span>))

  def test_removes_a_data_attribute_commonmarker_doesn_t_write = assert_equal "<div>Text.</div>", clean(%(<div data-x="1">Text.</div>))

  def test_removes_a_field_of_the_project_s_own = assert_equal "<p>Name </p>", clean(%(<p>Name <input type="text" name="q"></p>))

  def test_removes_a_disabled_field_that_is_no_checkbox = assert_equal "<p>Name </p>", clean(%(<p>Name <input type="text" disabled></p>))

  def test_removes_a_checkbox_that_isn_t_disabled = assert_equal "<p>Done </p>", clean(%(<p>Done <input type="checkbox"></p>))

  def test_prefixes_the_id_of_a_tag_as_github_does = assert_equal %(<div id="user-content-search-results">Text.</div>), clean(%(<div id="search-results">Text.</div>))

  def test_prefixes_the_name_of_a_tag_as_github_does = assert_equal %(<a name="user-content-install"></a>), clean(%(<a name="install"></a>))

  def test_prefixes_the_id_and_the_name_of_one_tag = assert_equal %(<a id="user-content-a" name="user-content-b"></a>), clean(%(<a id="a" name="b"></a>))

  def test_prefixes_the_id_of_an_element_that_only_has_the_class_of_rdoc_s_anchors = assert_equal %(<div id="user-content-a">Text.</div>), clean(%(<div class="legacy-anchor" id="a">Text.</div>))

  def test_leaves_an_id_that_has_the_prefix_as_it_is = assert_equal %(<h2 id="user-content-install">Install</h2>), clean(%(<h2 id="user-content-install">Install</h2>))

  FOOTNOTE = %(<a href="#fn-1" id="fnref-1" data-footnote-ref=""></a><section class="footnotes" data-footnotes=""><ol><li id="fn-1"></li></ol></section>)

  def test_leaves_the_ids_of_a_footnote_as_they_are = assert_equal FOOTNOTE, clean(FOOTNOTE)

  def test_prefixes_an_id_that_only_looks_like_a_footnote_s = assert_equal %(<li id="user-content-fn-1"></li><a id="user-content-fnref-1"></a>), clean(%(<li id="fn-1"></li><a id="fnref-1"></a>))

  def test_removes_a_link_to_javascript = assert_equal "<a>Click</a>", clean(%(<a href="javascript:steal()">Click</a>))

  def test_keeps_the_alternative_text_of_an_image_whatever_it_says = [
    "Join the chat at https://example.com/chat",
    "https://example.com/chat",
    "javascript://steal()",
    "chart.png",
    "&lt;b onclick=&quot;steal()&quot;&gt; at https://example.com?a=1&amp;b=2",
  ].each { assert_equal %(<img src="./badge.png" alt="#{it}">), clean(%(<img src="badge.png" alt="#{it}">)) }

  def test_removes_an_alternative_text_with_a_web_address_from_an_element_that_is_no_image = assert_equal "<p>Text.</p>", clean(%(<p alt="At https://example.com">Text.</p>))

  def test_keeps_a_url_in_every_attribute_the_allowlist_keeps_one_in = RDoculous::GitHubMarkdown::Allowlist::DEFAULT[:protocols].each do |element, attributes|
    attributes.each_key { |attribute| assert_equal %(<#{element} #{attribute}="../x.html">), clean(%(<#{element} #{attribute}="../x.html">)).delete_suffix("</#{element}>"), "#{element} #{attribute}" }
  end

  def test_keeps_a_bare_url_in_an_attribute_that_only_the_given_allowlist_keeps_one_in = assert_equal %(<a data-url="./x.png">x</a>), clean(%(<a data-url="x.png">x</a>), allowlist: with_data_url)

  def test_keeps_each_bare_url_of_a_srcset = assert_equal %(<source srcset="../a.png 1x, ./b.png 2x">), clean(%(<source srcset="../a.png 1x, b.png 2x">))

  def test_leaves_the_urls_of_a_srcset_as_written_when_the_given_allowlist_has_no_srcset
    allowlist = RDoculous::GitHubMarkdown::Allowlist::CONFIG.merge(attributes: { "source" => %w[media] }, protocols: { "a" => { "href" => [:relative] } })

    assert_equal %(<source media="a.png">), clean(%(<source media="a.png" srcset="a.png">), allowlist:)
  end

  def test_leaves_an_element_with_no_url_as_it_is = assert_equal %(<p>Text.</p>), clean(%(<p>Text.</p>))

  private def with_data_url
    allowlist = RDoculous::GitHubMarkdown::Allowlist::CONFIG.merge(protocols: { "a" => { "data-url" => ["http", "https", :relative] } })
    allowlist.merge(attributes: allowlist[:attributes].merge("a" => [*allowlist[:attributes]["a"], "data-url"]))
  end

  private def clean(html, allowlist: RDoculous::GitHubMarkdown::Allowlist::CONFIG) = RDoculous::GitHubMarkdown::Sanitizer.new(allowlist).clean(html)
end
