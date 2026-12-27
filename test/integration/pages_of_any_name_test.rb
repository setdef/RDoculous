# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require "uri"
require_relative "../test_helper"
require_relative "../support/repository"

class PagesOfAnyNameTest < Minitest::Test
  # Windows can't have ? or " in a name, so the unit tests have them.
  NAMES = ["a b", "c#", "100%", "%41", "q&a", "café"].freeze

  FOLDER = "why #1"

  README = "# Shop\n\n#{NAMES.map { "[It](#{RDoculous::PercentEscapes.write("#{FOLDER}/#{it}.md")})\n" }.join}".freeze

  FILES = { "README.md" => README, **NAMES.to_h { ["#{FOLDER}/#{it}.md", "# #{it}\n"] } }.freeze

  PAGES = NAMES.map { "#{FOLDER}/#{it}_md.html" }.sort.freeze

  MARKDOWN_FILES = PAGES.map { it.sub(/html\z/, "md") }.freeze

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_leads_to_each_page_in_aliki = assert_led("aliki")

  def test_leads_to_each_page_in_folio = assert_led("folio")

  def test_leads_to_each_page_in_kumiko = assert_led("kumiko")

  private def assert_led(theme)
    build(theme)

    assert_equal PAGES, reached("index.html", in_sidebar("index.html")) & PAGES, "The sidebar"
    assert_equal PAGES, reached("#{FOLDER}/index.html", in_text("#{FOLDER}/index.html")) & PAGES, "The folder's index"
    assert_equal MARKDOWN_FILES, reached("#{FOLDER}/index.md", in_markdown("#{FOLDER}/index.md")) & MARKDOWN_FILES, "The Markdown file of the folder's index"
    assert_equal PAGES, reached("index.html", in_text("index.html")) & PAGES, "The text of a page"
    assert_equal MARKDOWN_FILES, reached("index.md", in_markdown("index.md")) & MARKDOWN_FILES, "The text of a page's Markdown file"
  end

  private def build(theme)
    @repository.write(FILES.merge(RDoculous::SettingsFile::PATH => %(name "Shop"\nversions "trunk"\ntheme #{theme}\n))).commit
    err = StringIO.new

    assert_equal 0, RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root).run(["build"]), err.string
  end

  # The path of what each of +urls+ on +page+ leads to. Unlike a browser, URI
  # refuses a URL with a space or a % that starts no escape.
  private def reached(page, urls)
    base = URI.join("https://example.com/", page.sub(FOLDER, "why%20%231"))
    urls.map { URI.decode_uri_component(URI.join(base, it).path).delete_prefix("/") }.sort
  end

  private def in_sidebar(page) = hrefs(read(page)[%r{<nav[^>]*(?:sidebar-navigation|index).*?</nav>}m])

  private def in_text(page) = hrefs(read(page)[%r{<main.*</main>}m])

  private def in_markdown(file) = Commonmarker.parse(read(file)).walk.select { it.type == :link }.map(&:url)

  private def hrefs(html) = html.scan(/<a [^>]*?href="([^"#][^"]*)"/).flatten.map { CGI.unescapeHTML(it) }

  private def read(file) = File.read(File.join(@repository.root, "tmp/site/trunk", file), encoding: "UTF-8")
end
