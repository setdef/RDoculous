# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/live_html"
require_relative "support/markup"

# Nothing in a Markdown file runs on its page.
class HarmlessPageTest < Minitest::Test
  IMAGE = '<img src="x" onerror="alert(1)">'

  # Inside an <svg> or a <math>, <![CDATA[ starts text. Outside them, a browser
  # takes it for a comment that ends at the first >.
  HIDDEN = "<![CDATA[>\n#{IMAGE}".freeze

  OPENED = {
    "a paragraph" => "One <svg><math>\n#{HIDDEN}\n",
    "a paragraph with a script" => "One <svg><math>\n<![CDATA[>\n<script>alert(1)</script> #{IMAGE}\n",
    "a paragraph with a style sheet" => "<svg onload=alert(1)><math>\n<![CDATA[>\n<link rel=stylesheet href=//example.com>\n",
    "a paragraph with a drawing" => "<math><svg>\n<![CDATA[>\n<svg onload=alert(1)>\n",
    "a block with an element that ends itself" => "<div><math/>\n#{HIDDEN}\n</div>\n",
    "a block with another element that ends itself" => "<div><svg/>\n#{HIDDEN}\n</div>\n",
    "a line with an element that ends itself" => "One <svg/> #{HIDDEN}]]>\n",
    "a heading" => "# <svg><math>\n#{HIDDEN}\n",
    "a table" => "| a |\n| - |\n| <svg/><math/> |\n\n#{HIDDEN}\n",
    "a quotation" => "> <svg><math>\n> #{HIDDEN}\n",
    "a task" => "- [ ] <svg><math>\n\n  #{HIDDEN}\n",
    "a footnote" => "One.[^1]\n\n[^1]: <svg><math>\n\n    #{HIDDEN}\n",
    "front matter" => "---\ntitle: '<svg/><![CDATA[>#{IMAGE}'\n---\n\n#{HIDDEN}\n",
  }.freeze

  def test_runs_nothing_that_selma_takes_for_text = OPENED.each { |place, text| assert_empty LiveHtml.in(page(text)), place }

  # A browser takes tabs and line breaks out of a URL, and spaces before it.
  # RDoculous takes a folder off some of these as it leads them.
  URLS = %w[
    javascript:alert(1)
    JaVaScRiPt:alert(1)
    vbscript:alert(1)
    data:text/html,x
    java&#10;script:alert(1)
    java&#9;script:alert(1)
    &#1;javascript:alert(1)
    &#32;javascript:alert(1)
    javascript&colon;alert(1)
    %6Aavascript:alert(1)
    \\javascript:alert(1)
    /javascript:alert(1)
    /java&#9;script:alert(1)
    ./javascript:alert(1)
    ../javascript:alert(1)
    a/../javascript:alert(1)
    .//javascript:alert(1)
  ].freeze

  LINKS = ["[a](<%s>)", "![a](<%s>)", "[a]\n\n[a]: <%s>", "<%s>", "# [a](<%s>)", "| [a](<%s>) |\n| - |", "One.[^1]\n\n[^1]: [a](<%s>)", 'One <a href="%s">a</a>', '<p><a href="%s">a</a></p>'].freeze

  def test_runs_no_url_on_the_main_page = LINKS.product(URLS).each { |link, url| assert_runs_nothing(format(link, url), "README.md") }

  def test_runs_no_url_on_a_page_in_a_folder = LINKS.product(URLS).each { |link, url| assert_runs_nothing(format(link, url), "docs/guide.md") }

  OPENERS = ["<svg>", "<math>", "<svg/>", "<math/>", "<svg><math>", "<math><svg>", "<svg onload=alert(1)>", "<svg/><title>"].freeze

  LIVE = [IMAGE, "<svg onload=alert(1)>", "<script>alert(1)</script>", "<iframe src=//example.com>", '<a href="javascript:alert(1)">a</a>'].freeze

  TAGS = %w[</svg> </math> <mtext> </title> <style> </style> <textarea> <noscript> </script> <div> </div> <p> </p> <li> <table> <td> <b> </b>].freeze

  MARKS = ["]]>", "<!--", "-->", "<!-->", "<?x", "?>", "<div title='", "<", ">", '"', "'", "`", "# ", "- ", "> ", "| ", "x", "\n", "\n", "\n\n"].freeze

  PIECES = [*TAGS, *MARKS].freeze

  def test_runs_nothing_of_random_documents
    # The seed makes the same documents each time.
    random = Random.new(292)

    300.times { assert_runs_nothing(document(random), "README.md") }
  end

  private def document(random) = [OPENERS, ["<![CDATA[", "<![CDATA[>"], LIVE].flat_map { |kind| [*Array.new(random.rand(4)) { PIECES.sample(random:) }, kind.sample(random:)] }.join

  private def assert_runs_nothing(text, path) = assert_empty(LiveHtml.in(page(text, path)), text)

  private def page(text, path = "README.md")
    options = RDoc::Options.new.tap { it.main_page = "README.md" }
    store = RDoc::Store.new(options)
    RDoc::Parser.for(store.add_file("/version/#{path}", relative_name: path), text, options, RDoc::Stats.new(store, 1, 0)).scan.description
  end
end

# Nothing that a Markdown file links to runs from the Markdown copy of its page,
# in a program that shows Markdown without cleaning it.
class HarmlessCopyTest < Minitest::Test
  # Without the images, which aren't links, and run nothing.
  LINKS = HarmlessPageTest::LINKS.grep_v(/\A!/).freeze

  def test_runs_no_url_from_the_copy_of_the_main_page = LINKS.product(HarmlessPageTest::URLS).each { |link, url| assert_runs_nothing(format(link, url), "README.md") }

  def test_runs_no_url_from_the_copy_of_a_page_in_a_folder = LINKS.product(HarmlessPageTest::URLS).each { |link, url| assert_runs_nothing(format(link, url), "docs/guide.md") }

  private def assert_runs_nothing(text, path) = assert_empty(LiveHtml.in(Commonmarker.to_html(copy(text, path), options: RDoculous::GitHubMarkdown::OPTIONS)), text)

  private def copy(text, path)
    options = RDoc::Options.new.tap { it.main_page = "README.md" }
    store = RDoc::Store.new(options)
    file = store.add_file("/version/#{path}", relative_name: path)
    RDoc::Parser.for(file, text, options, RDoc::Stats.new(store, 1, 0)).scan
    Markup.written(RDoculous::MarkdownFiles::FileText.of(file, Destinations.to(Markup::PAGES).from("index.html")).blocks)
  end
end
