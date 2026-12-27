# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class GitHubMarkdownPageTest < Minitest::Test
  TOUR = { "doc/tour.md" => "# Tour\n" }.freeze

  APP = { "demos/app.js" => "start();\n" }.freeze

  def test_makes_a_page = assert_predicate file("doc/guide.md", "# Guide\n"), :text?

  def test_describes_the_page_by_the_words_of_its_first_paragraph = assert_equal "mise installs it: see mise.toml, or docs/v1.2.", described("# Guide\n\n[mise](https://mise.jdx.dev/) *installs* it: see `mise.toml`,\nor docs/v1.2.\n\nThen build.\n")

  def test_describes_the_page_by_what_a_reader_sees = assert_equal "Read this.", described("---\nstatus: draft\n---\n\n<!-- Version 4.0. -->\n\n<p>Raw.</p>\n\n# Guide\n\nRead <!-- soon -->this.\n")

  def test_leaves_images_out_of_the_page_s_description = assert_equal "It brews tea.", described("# Shop\n\n[![Release](a.svg)](b) ![Tests](c.svg)\n\nIt brews ![](cup.png) tea.\n")

  def test_cuts_a_long_description_after_a_whole_word = assert_equal "#{(['steep'] * 25).join(' ')}…", described("#{(['steep'] * 40).join(' ')}\n")

  def test_keeps_a_description_of_150_characters_whole = assert_equal "a" * 150, described("#{'a' * 150}\n")

  def test_cuts_a_long_description_without_spaces_at_150_characters = assert_equal "#{'茶' * 150}…", described("#{'茶' * 151}\n")

  def test_describes_a_page_without_a_paragraph_by_its_first_heading = assert_equal "Guide", described("# Guide\n\n```ruby\nputs 1\n```\n")

  def test_has_no_description_for_a_page_without_words = assert_equal "", described("![](a.png)\n")

  def test_renders_the_page_as_github_does = assert_includes html("> [!NOTE]\n> Read this.\n"), %(<div class="markdown-alert markdown-alert-note">)

  def test_shows_rdoc_s_other_formatters_an_empty_page = assert_equal "", file("doc/guide.md", "Read this.\n").search_snippet

  def test_keeps_front_matter_s_table_through_the_sanitizer = assert_includes html("---\nstatus: accepted\n---\n\n# Use a kettle\n"), "<th>status</th>"

  def test_keeps_the_page_s_raw_html_inside_its_text = assert_includes html("One</div></main>\n\n<details>\n\nTwo\n"), "<p>One</p>\n<details>\n<p>Two</p>\n</details>"

  def test_sends_a_link_to_a_markdown_file_to_its_page = assert_includes html("[the tour](tour/start.md#top)", others: { "doc/tour/start.md" => "# Start\n" }), 'href="tour/start_md.html#top"'

  def test_sends_a_link_to_an_rdoc_file_to_its_page = assert_includes html("[the FAQ](faq.rdoc)", others: { "doc/faq.rdoc" => "= FAQ\n" }), 'href="./faq_rdoc.html"'

  def test_keeps_the_query_of_a_link_to_a_page = assert_includes html("[the tour](tour.md?plain=1#top)", others: TOUR), 'href="tour_md.html?plain=1#top"'

  def test_names_a_page_s_folders_as_rdoc_does = assert_includes html("[the old guide](v1.0/guide.md)", others: { "doc/v1.0/guide.md" => "# Old guide\n" }), 'href="v1_0/guide_md.html"'

  def test_leads_a_link_from_the_root_to_a_page = assert_includes html("[the tour](/doc/tour.md)", others: TOUR), 'href="./tour_md.html"'

  def test_leads_a_link_from_the_root_from_the_page = assert_includes html("[prices](/data/prices.csv)"), 'href="../data/prices.csv"'

  def test_leads_a_link_to_a_ruby_file_in_lib_without_a_listing_to_the_file = assert_includes html("[the cart](../lib/shop/cart.rb#L3)"), 'href="../lib/shop/cart.rb#L3"'

  def test_notes_a_ruby_file_in_lib_without_a_listing_to_copy = assert_equal %w[lib/shop/cart.rb], noted("[the cart](../lib/shop/cart.rb#L3)")

  def test_sends_a_link_to_a_file_with_a_listing_to_its_page = assert_includes file("doc/guide.md", "[the app](../demos/app.js?plain=1#top)", part: Parts.scripts, others: APP).description, 'href="../demos/app_js.html?plain=1#top"'

  def test_notes_no_file_to_copy_for_a_link_to_a_file_with_a_listing = assert_empty file("doc/guide.md", "[the app](../demos/app.js)", part: Parts.scripts, others: APP).tap(&:description).store.linked_files

  def test_keeps_a_link_to_a_file_whose_name_is_a_class_s_but_is_no_source = assert_includes html("[the cart](../lib/shop/cart)"), 'href="../lib/shop/cart"'

  def test_leaves_a_fragment_of_a_page_rdoc_renders_as_it_is = assert_equal "label-Start", RDoculous::PageText.of(file("doc/faq.rdoc", "== Start\n")).anchor("label-Start")

  def test_sends_a_link_to_the_main_page_to_the_index = assert_includes html("[the README](../README.md#install)"), 'href="../index.html#install"'

  def test_sends_a_link_to_the_readme_to_its_page_when_another_file_is_the_main_page = assert_includes file("doc/guide.md", "[the README](../README.md)", main_page: nil, others: { "README.md" => "# Shop\n" }).description, 'href="../README_md.html"'

  def test_leads_a_link_from_the_root_on_a_page_two_folders_down = assert_includes file("examples/cart/README.md", "[the guide](/doc/guide.md) [the cart](/lib/shop/cart.rb)", others: { "doc/guide.md" => "# Guide\n" }).description, 'href="../../doc/guide_md.html">the guide</a> <a href="../../lib/shop/cart.rb"'

  def test_notes_the_file_a_page_shows_by_its_path_in_the_version = assert_equal %w[examples/cart/screen.png], file("examples/cart/README.md", "![The cart](screen.png)").tap(&:description).store.linked_files.to_a

  def test_notes_an_image_that_has_a_listing_as_well = assert_equal %w[demos/logo.svg], file("doc/guide.md", "![Logo](../demos/logo.svg)", part: Parts.scripts(".svg"), others: { "demos/logo.svg" => "<svg/>\n" }).tap(&:description).store.linked_files.to_a

  def test_keeps_an_image_that_has_a_listing_on_the_file = assert_includes file("doc/guide.md", "![Logo](../demos/logo.svg)", part: Parts.scripts(".svg"), others: { "demos/logo.svg" => "<svg/>\n" }).description, 'src="../demos/logo.svg"'

  def test_leaves_a_link_to_a_markdown_file_on_another_host = assert_includes html("[elsewhere](https://example.com/a.md)"), 'href="https://example.com/a.md"'

  def test_leaves_a_link_to_a_place_on_the_page_that_is_no_heading = assert_includes html("[below](#details)"), 'href="#details"'

  def test_leads_a_link_to_a_heading_of_the_page_to_its_id = assert_includes html("[below](#table-of-contents)\n\n## Table of contents\n"), 'href="#user-content-table-of-contents"'

  def test_leads_a_link_with_a_query_to_a_heading_of_the_page_to_its_id = assert_includes html("[below](?plain=1#start)\n\n## Start\n"), 'href="?plain=1#user-content-start"'

  def test_leads_a_link_to_a_repeated_heading_of_the_page_to_its_id = assert_includes html("[below](#same-1)\n\n# Same\n\n# Same\n"), 'href="#user-content-same-1"'

  def test_leads_a_link_to_a_heading_whose_id_is_percent_encoded = assert_includes html("[below](#caf%C3%A9)\n\n# Café\n"), 'href="#user-content-caf%C3%A9"'

  def test_leads_a_link_to_the_id_of_a_tag_to_its_prefixed_id = assert_includes html(%([below](#raw)\n\n<a id="raw"></a>\n)), 'href="#user-content-raw"'

  def test_leads_a_link_to_the_name_of_a_tag_to_its_prefixed_name = assert_includes html(%([below](#old)\n\n<a name="old"></a>\n)), 'href="#user-content-old"'

  # Each has an id that starts as a footnote's does.
  LIKE_FOOTNOTES = "## Fn issue\n\n<p id=\"fn-a-b\">Raw.</p>\n\n[heading](#fn-issue) [raw](#fn-a-b)\n\n"

  FOOTNOTES = "One[^issue], two[^a-b], three[^é], four[^issue], and five[^1].\n\n[^issue]: Issue.\n[^a-b]: Hyphen.\n[^é]: Accent.\n[^1]: Number.\n"

  def test_leads_each_mark_to_its_note_and_each_arrow_to_its_mark
    page = html(LIKE_FOOTNOTES + FOOTNOTES)
    marks = page.scan(/<a href="#([^"]*)" id="([^"]*)" data-footnote-ref/)
    notes = page.scan(%r{<li id="([^"]*)">\s*<p>(\w+)\.(.*?)</p>}m).to_h { |id, text, arrows| [text, [id, arrows.scan(/href="#([^"]*)"/).flatten]] }

    assert_equal %w[Issue Hyphen Accent Issue Number], marks.map { |note, _| notes.find { |_, (id, _)| id == note }&.first }
    assert_equal marks.group_by(&:first).transform_values { |found| found.map(&:last) }, notes.values.to_h
  end

  def test_leads_each_link_to_its_own_when_a_heading_or_raw_html_has_an_id_like_a_footnote_s
    page = html(LIKE_FOOTNOTES + FOOTNOTES)
    ids = page.scan(/\s(id)="([^"]*)"/).map(&:last)

    assert_empty ids.tally.select { |_, count| count > 1 }
    assert_equal %w[h2 p], %w[heading raw].map { |text| page[/href="#([^"]*)">#{text}</, 1].then { page[/<(\w+)[^>]* id="#{it}"/, 1] } }
  end

  def test_leaves_a_link_to_a_footnote_as_written = assert_includes html("A claim.[^1]\n\n[^1]: The source.\n"), 'href="#fn-1"'

  def test_leads_a_link_to_a_heading_of_another_page_to_its_id = assert_includes file("doc/guide.md", "[the tour](tour.md#start)", others: { "doc/tour.md" => "# Tour\n\n## Start\n" }).description, 'href="tour_md.html#user-content-start"'

  def test_leads_a_link_to_a_heading_of_the_main_page_to_its_id = assert_includes file("doc/guide.md", "[the README](../README.md#install)", others: { "README.md" => "## Install\n" }).description, 'href="../index.html#user-content-install"'

  def test_keeps_the_query_of_a_link_to_a_heading = assert_includes file("doc/guide.md", "[the tour](tour.md?plain=1#start)", others: { "doc/tour.md" => "## Start\n" }).description, 'href="tour_md.html?plain=1#user-content-start"'

  def test_leaves_a_link_to_another_page_s_missing_heading_as_written = assert_includes file("doc/guide.md", "[the tour](tour.md#end)", others: { "doc/tour.md" => "## Start\n" }).description, 'href="tour_md.html#end"'

  def test_leaves_a_link_to_a_place_on_a_page_of_rdoc_as_written = assert_includes file("doc/guide.md", "[the FAQ](faq.rdoc#label-Start)", others: { "doc/faq.rdoc" => "== Start\n" }).description, 'href="faq_rdoc.html#label-Start"'

  def test_leaves_a_link_to_a_file_the_run_doesn_t_hold_as_written = assert_includes file("examples/cart/README.md", "[the guide](/doc/guide.md#start)").description, 'href="../../doc/guide.md#start"'

  def test_leaves_a_link_to_a_heading_on_another_host_as_written_though_the_run_holds_a_page_at_its_path = assert_includes file("doc/guide.md", "[elsewhere](https://example.com/a.md#start)", others: { "doc/https:/example.com/a.md" => "## Start\n" }).description, 'href="https://example.com/a.md#start"'

  def test_leaves_a_link_to_a_heading_on_another_host_as_written = assert_includes html("[elsewhere](https://example.com/a.md#start)\n\n## Start\n"), 'href="https://example.com/a.md#start"'

  AROUND = Parts.gem("/CONTRIBUTING.md", "/docs", "/logo.png")

  def test_leads_a_link_out_of_the_project_to_the_host = assert_equal(
    %w[https://example.com/CONTRIBUTING.md?plain=1#tests https://example.com/docs https://example.com/logo.png https://example.com/CONTRIBUTING.md],
    around(%([a](../../../CONTRIBUTING.md?plain=1#tests) [b](/docs/) [c](../../../logo.png) <a href="../../../CONTRIBUTING.md">d</a>\n))
  )

  def test_leaves_a_link_to_what_the_repository_lacks_as_written = assert_equal %w[../../../gone.md ../../../../CONTRIBUTING.md], around("[a](../../../gone.md) [b](../../../../CONTRIBUTING.md)\n")

  def test_leaves_an_image_from_outside_the_project_as_written = assert_equal %w[../../../logo.png ../../../logo.png], around(%(![a](../../../logo.png) <img src="../../../logo.png">\n))

  def test_leaves_a_link_to_a_markdown_file_out_of_the_version = assert_includes html("[outside](../../other.md)"), 'href="../../other.md"'

  def test_leaves_a_link_to_another_file = assert_includes html("[prices](prices.csv)"), 'href="./prices.csv"'

  def test_leads_an_image_from_the_root_from_the_page = assert_includes html("![A chart](/doc/images/chart.png)"), '<img src="images/chart.png" alt="A chart" />'

  def test_leaves_an_image_that_names_a_markdown_file_as_it_leads = assert_includes html("![A page](tour.md)"), '<img src="./tour.md"'

  def test_leads_the_url_of_a_tag_that_starts_with_a_slash_from_the_root = assert_includes html(%(<img src="/doc/images/raw.png">\n)), '<img src="images/raw.png">'

  def test_leads_the_url_of_a_tag_in_a_paragraph_that_starts_with_a_slash_from_the_root = assert_includes html(%(See <a href="/LICENSE">the license</a>.\n)), '<a href="../LICENSE">'

  def test_sends_a_link_in_raw_html_to_a_page_and_its_heading = assert_includes file("doc/guide.md", %(<p><a href="tour.md?a=1&amp;b=2#start">Tour</a></p>\n), others: { "doc/tour.md" => "## Start\n" }).description, 'href="tour_md.html?a=1&amp;b=2#user-content-start"'

  def test_leads_a_link_in_raw_html_to_a_heading_of_the_page_to_its_id = assert_includes html(%(<a href="#start">Start</a>\n\n## Start\n)), 'href="#user-content-start"'

  def test_keeps_the_url_of_a_tag_that_starts_with_two_slashes_as_written = assert_includes html(%(<img src="//example.com/raw.png">\n)), '<img src="//example.com/raw.png">'

  def test_notes_the_file_a_tag_leads_to_from_the_root = assert_equal %w[data/prices.csv], noted(%(<a href="/data/prices.csv">prices</a>\n))

  def test_notes_the_files_a_picture_leads_to_from_the_root = assert_equal %w[doc/images/dark.png doc/images/light.png], noted(%(<picture><source srcset="/doc/images/dark.png"><img src="/doc/images/light.png"></picture>\n))

  def test_leads_the_url_of_a_tag_on_the_main_page_s_copy_from_its_own_path
    page = file("profile/README.md", %(<img src="/doc/logo.png">), main_page: "profile/README.md")
    page.description

    assert_includes RDoculous::MainPageCopy.new(page).description, '<img src="../doc/logo.png">'
  end

  def test_leads_each_url_of_a_page_from_the_repository_s_root = assert_equal(
    ['href="tour_md.html"', 'src="logo.png"', 'src="logo.png"'],
    file("doc/guide.md", %([the tour](/gems/cart/doc/tour.md) ![](/gems/cart/doc/logo.png) <img src="/gems/cart/doc/logo.png">\n), part: Parts.docs(surroundings: RDoculous::Surroundings::NONE.with(root: RDoculous::RootPath.new("gems/cart/"))), others: TOUR).description.scan(/(?:href|src)="[^"]*"/).map { it.sub('"./', '"') }
  )

  def test_notes_the_file_a_link_leads_to = assert_equal %w[data/prices.csv], noted("[prices](/data/prices.csv)")

  def test_notes_the_file_an_image_shows = assert_equal %w[doc/images/chart.png], noted("![A chart](images/chart.png)")

  def test_notes_the_file_a_tag_in_a_block_shows = assert_equal %w[doc/images/raw.png], noted(%(<img src="images/raw.png">\n))

  def test_notes_the_files_the_longer_description_of_an_image_and_the_source_of_a_quote_name = assert_equal %w[doc/logo.png doc/logo.txt doc/source.html], noted(%(<p><img src="logo.png" longdesc="logo.txt"><q cite="source.html">Q</q></p>\n))

  def test_notes_the_files_a_picture_shows_for_a_dark_theme = assert_equal %w[doc/images/dark.png doc/images/light.png], noted(%(<picture><source srcset="images/dark.png"><img src="images/light.png"></picture>\n))

  def test_notes_the_file_a_tag_in_a_paragraph_links_to = assert_equal %w[doc/prices.csv], noted(%(See <a href="prices.csv">prices</a>.\n))

  def test_notes_no_file_for_a_link_to_a_page = assert_empty noted("[the tour](tour.md)", others: TOUR)

  def test_leads_a_link_on_a_main_page_in_a_folder_from_the_file_s_folder
    page = file("profile/README.md", "![A logo](images/logo.png) [the guide](guide.md)", main_page: "profile/README.md", others: { "profile/guide.md" => "# Guide\n" })

    assert_includes page.description, '<img src="profile/images/logo.png"'
    assert_includes page.description, 'href="profile/guide_md.html"'
  end

  def test_leads_raw_html_on_a_main_page_in_a_folder_from_the_file_s_folder
    page = file("profile/README.md", %(<p><img src="images/logo.png"> <a href="guide.md">Guide</a></p>\n), main_page: "profile/README.md", others: { "profile/guide.md" => "# Guide\n" })

    assert_equal %w[profile/images/logo.png profile/guide_md.html], page.description.scan(/(?:src|href)="([^"]*)"/).flatten
    assert_equal %w[images/logo.png guide_md.html], RDoculous::MainPageCopy.new(page).description.scan(/(?:src|href)="([^"]*)"/).flatten.map { it.delete_prefix("./") }
  end

  def test_leads_a_video_s_thumbnail_on_a_main_page_in_a_folder_from_the_file_s_folder = assert_includes file("profile/README.md", "[![Demo](demo.png)](https://github.com/user-attachments/assets/01234567-89ab-cdef-0123-456789abcdef)\n", main_page: "profile/README.md").description, 'src="profile/demo.png"'

  def test_notes_no_file_that_only_removed_html_leads_to = assert_empty noted(%(<link href="site.css"><noscript><img src="a.png"></noscript>\n))

  def test_leads_the_main_page_s_copy_from_its_own_path
    page = file("profile/README.md", "![A logo](images/logo.png)", main_page: "profile/README.md")
    page.description

    assert_includes RDoculous::MainPageCopy.new(page).description, '<img src="images/logo.png"'
  end

  def test_titles_the_page_with_its_first_heading = assert_equal "The guide", RDoculous::Page.of(file("doc/guide.md", "Intro.\n\n## The `guide`\n")).title

  def test_titles_a_page_without_a_heading_with_its_name = assert_equal "guide", RDoculous::Page.of(file("doc/guide.md", "Intro.\n")).title

  private def described(text) = file("doc/guide.md", text).comment.text

  private def file(name, text, main_page: "README.md", part: nil, others: {})
    options = RDoc::Options.new
    options.main_page = main_page
    options.place(part) if part
    store = shop(options)
    others.each { |other, other_text| scanned(store, options, other, other_text) }
    scanned(store, options, name, text)
  end

  private def scanned(store, options, name, text)
    top_level = store.add_file("/version/#{name}", relative_name: name)
    RDoc::Parser.for(top_level, text, options, RDoc::Stats.new(store, 1, 0)).scan
  end

  private def shop(options)
    store = RDoc::Store.new(options)
    store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop").add_class(RDoc::NormalClass, "Cart")
    store
  end

  private def around(text) = file("doc/guide.md", text, part: AROUND).description.scan(/(?:href|src)="([^"]*)"/).flatten

  private def html(text, others: {}) = file("doc/guide.md", text, others:).description

  private def noted(text, others: {}) = file("doc/guide.md", text, others:).tap(&:description).store.linked_files.to_a
end
