# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class CanonicalLinkTest < Minitest::Test
  BASE = "https://example.com/docs/"

  SETTING = %(canonical-root "https://example.com/docs"\n)

  # Has a page of each kind, including the copy of a main page in a folder.
  FILES = {
    "README.md" => "# Shop\n\nThe README.\n",
    "profile/README.md" => "# Org\n\nThe profile.\n",
    "doc/guide.md" => "# Guide\n\nRead this.\n",
    "examples/cart.rb" => "# Prints the cart.\nputs 1\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\n  # Opens the shop.\n  def self.open = nil\nend\n",
  }.freeze

  SETTINGS = %(main-page "profile/README.md"\nsection path="examples/**" with-files="rb"\n)

  PAGES = %w[Shop.html README_md.html doc/guide_md.html doc/index.html examples/cart_rb.html examples/index.html index.html profile/README_md.html profile/index.html].freeze

  INDEXED = ["index.html", *%w[trunk v1.0 latest].product(PAGES).map { it.join("/") }].freeze

  def teardown = @folders.to_a.each { FileUtils.rm_rf(it) }

  def test_gives_every_page_its_own_address_in_aliki = assert_addressed(INDEXED, "theme aliki\n")

  def test_gives_every_page_its_own_address_in_folio = assert_addressed(INDEXED, "theme folio\n")

  def test_gives_every_page_its_own_address_in_kumiko = assert_addressed(INDEXED, "theme kumiko\n")

  def test_gives_every_page_its_own_address_with_trunk_at_the_root = assert_addressed([*PAGES, *%w[v1.0 latest].product(PAGES).map { it.join("/") }], "root trunk\n")

  def test_gives_every_page_its_own_address_with_the_latest_release_at_the_root = assert_addressed([*PAGES, *%w[trunk v1.0].product(PAGES).map { it.join("/") }], "root latest\n")

  def test_gives_every_page_its_own_address_with_the_latest_version_alone = assert_addressed(["index.html", *PAGES.map { "latest/#{it}" }], "versions latest\n")

  def test_gives_the_index_of_a_version_without_a_main_page_its_own_address = %w[aliki folio kumiko].each do |theme|
    public = build({ "doc/guide.md" => "# Guide\n" }, %(#{SETTING}theme #{theme}\n))

    %w[trunk/index.html trunk/doc/guide_md.html latest/index.html].each { assert_equal ["#{BASE}#{it}"], canonicals(public, it), "#{theme}: #{it}" }
  end

  # RDoc writes the page of a file, and RDoculous the main page's second page and
  # the index of a folder.
  def test_gives_a_page_its_address_whatever_its_file_is_called = %w[aliki folio kumiko].each do |theme|
    public = build({ "README.md" => "# Shop\n", "why #1/README.md" => "# Org\n", "why #1/100% café.md" => "# Guide\n" }, %(#{SETTING}main-page "why #1/README.md"\ntheme #{theme}\n))

    { "100% café_md.html" => "100%25%20caf%C3%A9_md.html", "README_md.html" => "README_md.html", "index.html" => "index.html" }.each do |file, address|
      assert_equal ["#{BASE}trunk/why%20%231/#{address}"], canonicals(public, "trunk/why #1/#{file}"), "#{theme}: #{file}"
    end
  end

  def test_gives_no_page_an_address_without_the_setting = %w[aliki folio kumiko].each do |theme|
    public = build(FILES, "#{SETTINGS}theme #{theme}\n")

    pages(public).each { refute_match(/rel="canonical"|og:url/, File.read(File.join(public, it)), "#{theme}: #{it}") }
  end

  def test_gives_a_project_s_front_page_template_the_front_page_s_address = assert_equal "#{BASE}index.html", front_page(%(#{SETTING}version-index "front.erb"\n))

  def test_gives_a_project_s_front_page_template_no_address_without_the_setting = assert_equal "none", front_page(%(version-index "front.erb"\n))

  private def front_page(settings) = File.read(File.join(build(FILES.merge("front.erb" => "<%= canonical_url || 'none' %>"), settings), "index.html"))

  private def assert_addressed(expected, settings)
    public = build(FILES, SETTING + SETTINGS + settings)

    assert_equal expected.sort, pages(public)
    expected.each do |page|
      assert_equal ["#{BASE}#{page}"], canonicals(public, page), page
      assert_equal ["#{BASE}#{page}"], File.read(File.join(public, page)).scan(/<meta property="og:url" content="([^"]*)">/).flatten, page
    end
  end

  private def canonicals(public, page) = File.read(File.join(public, page)).scan(/<link rel="canonical" href="([^"]*)">/).flatten

  private def pages(public) = Dir.glob("**/*.html", base: public).sort

  private def build(files, settings)
    repository = Repository.new.write(files.merge(RDoculous::SettingsFile::PATH => settings)).commit(tag: "v1.0.0")
    parent = Dir.mktmpdir("rdoculous-canonical-test-")
    (@folders ||= []).push(repository.root, parent)
    File.join(parent, "public").tap { RDoculous::Site.new(project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc")), output: RDoculous::OutputFolder.new(it), console: RDoculous::NoConsole::NONE).build }
  end
end
