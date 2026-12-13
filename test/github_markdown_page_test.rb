# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class GitHubMarkdownPageTest < Minitest::Test
  def test_parses_a_markdown_file_with_github_s_markdown = assert_instance_of RDoculous::GitHubMarkdown::Parser, parser("doc/guide.md")

  def test_parses_a_markdown_file_whose_extension_is_in_capitals_too = assert_instance_of RDoculous::GitHubMarkdown::Parser, parser("doc/GUIDE.MD")

  def test_leaves_another_file_to_rdoc = assert_instance_of RDoc::Parser::Simple, parser("doc/guide.rdoc")

  def test_leaves_a_file_whose_name_only_holds_md_to_rdoc = refute_instance_of RDoculous::GitHubMarkdown::Parser, parser("doc/guide.md.rdoc")

  def test_makes_a_page = assert_predicate file("doc/guide.md", "# Guide\n"), :text?

  def test_keeps_the_file_s_text_for_aliki_s_description = assert_equal "# Guide\n\nRead this.", file("doc/guide.md", "# Guide\n\nRead this.\n").comment.text

  def test_renders_the_page_as_github_does = assert_includes html("> [!NOTE]\n> Read this.\n"), %(<div class="markdown-alert markdown-alert-note">)

  def test_shows_rdoc_s_other_formatters_an_empty_page = assert_equal "", file("doc/guide.md", "Read this.\n").search_snippet

  def test_sends_a_link_to_a_markdown_file_to_its_page = assert_includes html("[the tour](tour/start.md#top)"), 'href="tour/start_md.html#top"'

  def test_sends_a_link_to_an_rdoc_file_to_its_page = assert_includes html("[the FAQ](faq.rdoc)"), 'href="./faq_rdoc.html"'

  def test_keeps_the_query_of_a_link_to_a_page = assert_includes html("[the tour](tour.md?plain=1#top)"), 'href="tour_md.html?plain=1#top"'

  def test_names_a_page_s_folders_as_rdoc_does = assert_includes html("[the old guide](v1.0/guide.md)"), 'href="v1_0/guide_md.html"'

  def test_leads_a_link_from_the_root_to_a_page = assert_includes html("[the tour](/doc/tour.md)"), 'href="./tour_md.html"'

  def test_leads_a_link_from_the_root_from_the_page = assert_includes html("[prices](/data/prices.csv)"), 'href="../data/prices.csv"'

  def test_sends_a_link_to_a_ruby_file_in_lib_to_its_class_s_page = assert_includes html("[the cart](../lib/shop/cart.rb#L3)"), 'href="../Shop/Cart.html"'

  def test_sends_a_link_to_a_file_with_a_listing_to_its_page = assert_includes file("doc/guide.md", "[the app](../demos/app.js?plain=1#top)", part: Parts.scripts).description, 'href="../demos/app_js.html?plain=1#top"'

  def test_notes_no_file_to_copy_for_a_link_to_a_file_with_a_listing = assert_empty file("doc/guide.md", "[the app](../demos/app.js)", part: Parts.scripts).tap(&:description).store.linked_files

  def test_keeps_a_link_to_a_file_whose_name_is_a_class_s_but_is_no_source = assert_includes html("[the cart](../lib/shop/cart)"), 'href="../lib/shop/cart"'

  def test_leaves_a_fragment_of_a_page_rdoc_renders_as_it_is = assert_equal "label-Start", RDoculous::PageText.of(file("doc/faq.rdoc", "== Start\n")).anchor("label-Start")

  def test_sends_a_link_to_the_main_page_to_the_index = assert_includes html("[the README](../README.md#install)"), 'href="../index.html#install"'

  def test_sends_a_link_to_the_readme_to_its_page_when_another_file_is_the_main_page = assert_includes file("doc/guide.md", "[the README](../README.md)", main_page: nil).description, 'href="../README_md.html"'

  def test_leads_a_link_on_a_page_of_a_placed_run_from_its_path_in_the_version = assert_includes file("cart/README.md", "[the guide](/doc/guide.md) [the cart](/lib/shop/cart.rb)", part: Parts.viewer).description, 'href="../../doc/guide_md.html">the guide</a> <a href="../../Shop/Cart.html"'

  def test_notes_the_file_a_page_of_a_placed_run_shows_by_its_path_in_the_version = assert_equal %w[examples/cart/screen.png], file("cart/README.md", "![The cart](screen.png)", part: Parts.viewer).tap(&:description).store.linked_files.to_a

  def test_leaves_a_link_to_a_markdown_file_on_another_host = assert_includes html("[elsewhere](https://example.com/a.md)"), 'href="https://example.com/a.md"'

  def test_leaves_a_link_to_a_place_on_the_page_that_is_no_heading = assert_includes html("[below](#details)"), 'href="#details"'

  def test_leads_a_link_to_a_heading_of_the_page_to_its_id = assert_includes html("[below](#table-of-contents)\n\n## Table of contents\n"), 'href="#user-content-table-of-contents"'

  def test_leads_a_link_with_a_query_to_a_heading_of_the_page_to_its_id = assert_includes html("[below](?plain=1#start)\n\n## Start\n"), 'href="?plain=1#user-content-start"'

  def test_leads_a_link_to_a_repeated_heading_of_the_page_to_its_id = assert_includes html("[below](#same-1)\n\n# Same\n\n# Same\n"), 'href="#user-content-same-1"'

  def test_leads_a_link_to_a_heading_whose_id_is_percent_encoded = assert_includes html("[below](#caf%C3%A9)\n\n# Café\n"), 'href="#user-content-caf%C3%A9"'

  def test_leads_a_link_to_the_id_of_a_tag_to_its_prefixed_id = assert_includes html(%([below](#raw)\n\n<a id="raw"></a>\n)), 'href="#user-content-raw"'

  def test_leads_a_link_to_the_name_of_a_tag_to_its_prefixed_name = assert_includes html(%([below](#old)\n\n<a name="old"></a>\n)), 'href="#user-content-old"'

  def test_leaves_a_link_to_a_footnote_as_written = assert_includes html("A claim.[^1]\n\n[^1]: The source.\n"), 'href="#fn-1"'

  def test_leads_a_link_to_a_heading_of_another_page_to_its_id = assert_includes file("doc/guide.md", "[the tour](tour.md#start)", others: { "doc/tour.md" => "# Tour\n\n## Start\n" }).description, 'href="tour_md.html#user-content-start"'

  def test_leads_a_link_to_a_heading_of_the_main_page_to_its_id = assert_includes file("doc/guide.md", "[the README](../README.md#install)", others: { "README.md" => "## Install\n" }).description, 'href="../index.html#user-content-install"'

  def test_keeps_the_query_of_a_link_to_a_heading = assert_includes file("doc/guide.md", "[the tour](tour.md?plain=1#start)", others: { "doc/tour.md" => "## Start\n" }).description, 'href="tour_md.html?plain=1#user-content-start"'

  def test_leaves_a_link_to_another_page_s_missing_heading_as_written = assert_includes file("doc/guide.md", "[the tour](tour.md#end)", others: { "doc/tour.md" => "## Start\n" }).description, 'href="tour_md.html#end"'

  def test_leaves_a_link_to_a_place_on_a_page_of_rdoc_as_written = assert_includes file("doc/guide.md", "[the FAQ](faq.rdoc#label-Start)", others: { "doc/faq.rdoc" => "== Start\n" }).description, 'href="faq_rdoc.html#label-Start"'

  def test_leaves_a_link_to_a_file_the_run_doesn_t_hold_as_written = assert_includes file("cart/README.md", "[the guide](/doc/guide.md#start)", part: Parts.viewer).description, 'href="../../doc/guide_md.html#start"'

  def test_leads_a_link_to_a_heading_of_a_page_in_the_same_placed_run_to_its_id = assert_includes file("cart/README.md", "[the tour](tour.md#start)", part: Parts.viewer, others: { "cart/tour.md" => "## Start\n" }).description, 'href="tour_md.html#user-content-start"'

  def test_leaves_a_link_to_a_heading_on_another_host_as_written_though_the_run_holds_a_page_at_its_path = assert_includes file("doc/guide.md", "[elsewhere](https://example.com/a.md#start)", others: { "doc/https:/example.com/a.md" => "## Start\n" }).description, 'href="https://example.com/a.md#start"'

  def test_leaves_a_link_to_a_heading_of_a_file_outside_a_placed_run_as_written = assert_includes file("cart/README.md", "[the tour](../../tour.md#start)", part: Parts.viewer, others: { "tour.md" => "## Start\n" }).description, 'href="../../tour_md.html#start"'

  def test_leaves_a_link_to_a_heading_on_another_host_as_written = assert_includes html("[elsewhere](https://example.com/a.md#start)\n\n## Start\n"), 'href="https://example.com/a.md#start"'

  def test_leaves_a_link_to_a_markdown_file_out_of_the_version = assert_includes html("[outside](../../other.md)"), 'href="../../other.md"'

  def test_leaves_a_link_to_another_file = assert_includes html("[prices](prices.csv)"), 'href="./prices.csv"'

  def test_leads_an_image_from_the_root_from_the_page = assert_includes html("![A chart](/doc/images/chart.png)"), '<img src="images/chart.png" alt="A chart" />'

  def test_leaves_an_image_that_names_a_markdown_file_as_it_leads = assert_includes html("![A page](tour.md)"), '<img src="./tour.md"'

  def test_leads_the_url_of_a_tag_that_starts_with_a_slash_from_the_root = assert_includes html(%(<img src="/doc/images/raw.png">\n)), '<img src="images/raw.png">'

  def test_leads_the_url_of_a_tag_in_a_paragraph_that_starts_with_a_slash_from_the_root = assert_includes html(%(See <a href="/LICENSE">the license</a>.\n)), '<a href="../LICENSE">'

  def test_keeps_the_url_of_a_tag_that_starts_with_two_slashes_as_written = assert_includes html(%(<img src="//example.com/raw.png">\n)), '<img src="//example.com/raw.png">'

  def test_notes_the_file_a_tag_leads_to_from_the_root = assert_equal %w[data/prices.csv], noted(%(<a href="/data/prices.csv">prices</a>\n))

  def test_notes_the_files_a_picture_leads_to_from_the_root = assert_equal %w[doc/images/dark.png doc/images/light.png], noted(%(<picture><source srcset="/doc/images/dark.png"><img src="/doc/images/light.png"></picture>\n))

  def test_leads_the_url_of_a_tag_on_the_main_page_s_copy_from_its_own_path
    page = file("profile/README.md", %(<img src="/doc/logo.png">), main_page: "profile/README.md")
    page.description

    assert_includes RDoculous::MainPageCopy.new(page).description, '<img src="../doc/logo.png">'
  end

  def test_notes_the_file_a_link_leads_to = assert_equal %w[data/prices.csv], noted("[prices](/data/prices.csv)")

  def test_notes_the_file_an_image_shows = assert_equal %w[doc/images/chart.png], noted("![A chart](images/chart.png)")

  def test_notes_the_file_a_tag_in_a_block_shows = assert_equal %w[doc/images/raw.png], noted(%(<img src="images/raw.png">\n))

  def test_notes_the_files_a_picture_shows_for_a_dark_theme = assert_equal %w[doc/images/dark.png doc/images/light.png], noted(%(<picture><source srcset="images/dark.png"><img src="images/light.png"></picture>\n))

  def test_notes_the_file_a_tag_in_a_paragraph_links_to = assert_equal %w[doc/prices.csv], noted(%(See <a href="prices.csv">prices</a>.\n))

  def test_notes_no_file_for_a_link_to_a_page = assert_empty noted("[the tour](tour.md)")

  def test_leads_a_link_on_a_main_page_in_a_folder_from_the_file_s_folder
    page = file("profile/README.md", "![A logo](images/logo.png) [the guide](guide.md)", main_page: "profile/README.md")

    assert_includes page.description, '<img src="profile/images/logo.png"'
    assert_includes page.description, 'href="profile/guide_md.html"'
  end

  def test_leads_the_main_page_s_copy_from_its_own_path
    page = file("profile/README.md", "![A logo](images/logo.png)", main_page: "profile/README.md")
    page.description

    assert_includes RDoculous::MainPageCopy.new(page).description, '<img src="images/logo.png"'
  end

  def test_titles_the_page_with_its_first_heading = assert_equal "The guide", RDoculous::Page.of(file("doc/guide.md", "Intro.\n\n## The `guide`\n")).title

  def test_titles_a_page_without_a_heading_with_its_name = assert_equal "guide", RDoculous::Page.of(file("doc/guide.md", "Intro.\n")).title

  private def parser(name)
    options = RDoc::Options.new
    Dir.mktmpdir do |folder|
      path = File.join(folder, name).tap { FileUtils.mkdir_p(File.dirname(it)) }
      File.write(path, "# Guide\n")
      top_level = RDoc::Store.new(options).add_file(path, relative_name: name)
      RDoc::Parser.for(top_level, "# Guide\n", options, RDoc::Stats.new(top_level.store, 1, 0))
    end
  end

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

  private def html(text) = file("doc/guide.md", text).description

  private def noted(text) = file("doc/guide.md", text).tap(&:description).store.linked_files.to_a
end
