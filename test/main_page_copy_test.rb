# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class MainPageCopyTest < Minitest::Test
  def test_copies_the_main_page_alone_at_the_path_it_would_have_were_it_not_the_main_page
    options = RDoc::Options.new
    options.main_page = "README.md"
    store = RDoc::Store.new(options)
    files = [store.add_file("README.md"), store.add_file("doc/guide.md")]

    assert_equal ["README_md.html"], RDoculous::MainPageCopy.of(files).map(&:path)
  end

  def test_leads_the_text_from_the_copy_s_own_page_for_a_main_page_in_a_folder
    file = main_page_in_a_folder("[the guide](guide.md) ![logo](images/logo.png)")

    assert_equal %(\n<p><a href="guide_md.html">the guide</a> <img src="images/logo.png" alt="logo"></p>\n), RDoculous::MainPageCopy.new(file).description
    assert_includes file.description, 'href="profile/guide_md.html"'
  end

  def test_puts_html_before_the_text_of_the_copy_alone
    file = main_page_in_a_folder("Read this.")

    assert_equal "<hr>\n<p>Read this.</p>\n", RDoculous::MainPageCopy.new(file).with_under_title("<hr>").description
    assert_equal "\n<p>Read this.</p>\n", file.description
  end

  def test_writes_the_text_with_the_run_s_options
    copy = RDoculous::MainPageCopy.new(main_page_in_a_folder("See Tea and Cup.", autolink_excluded_words: %w[Tea]))

    assert_equal %(\n<p>See Tea and <a href="../Cup.html"><code>Cup</code></a>.</p>\n), copy.description
  end

  def test_says_nothing_of_a_reference_that_leads_nowhere = assert_silent { RDoculous::MainPageCopy.new(main_page_in_a_folder("See rdoc-ref:Gone.")).description }

  private def main_page_in_a_folder(text, **choices)
    options = RDoc::Options.new(choices.transform_keys(&:to_s))
    options.main_page = "profile/README.md"
    store = RDoc::Store.new(options)
    store.add_file("profile/guide.md", parser: RDoc::Parser::Simple)
    %w[Tea Cup].each { store.add_file("lib/tea.rb").add_class(RDoc::NormalClass, it) }
    file = store.add_file("profile/README.md")
    file.comment = RDoc::Comment.new(text).tap { it.format = "markdown" }
    file
  end
end
