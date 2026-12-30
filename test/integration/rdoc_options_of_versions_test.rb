# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class RDocOptionsOfVersionsTest < Minitest::Test
  FILES = {
    "README.rdoc" => "= Shop\n\nSee Cart, start.rdoc, and {pay}[guides/howto/pay.rdoc].\n",
    "doc/tea.rdoc" => "= Tea\n",
    "guides/start.rdoc" => "= Start\n\nSee howto/pay.rdoc or {pay}[howto/pay.rdoc].\n",
    "guides/howto/pay.rdoc" => "= Pay\n\nBack to {start}[../start.rdoc].\n",
    "static/CNAME" => "example.com\n",
    "static/img/logo.png" => "A logo.\n",
    "lib/shop.rb" => <<~RUBY,
      # Sells **fine tea**, not a Cart. Call #open, or +open+.
      class Shop
        include Counting

        # Opens the shop.
        def open
          1 + 1
        end

        private

        # Counts the till.
        def till = 1
      end

      # Mixed in.
      module Counting
        # Counts.
        def count = 1
      end

      # A cart.
      class Cart
      end
    RUBY
  }.freeze

  # What rdoc writes with each option, and not without it, into the page of a
  # class.
  WRITTEN = {
    "markup: markdown" => "<strong>fine tea</strong>",
    "visibility: :private" => "Counts the till.",
    "hyperlink_all: true" => ', or <a href="Shop.html#method-i-open">',
    "show_hash: true" => "<code>#open</code>",
    "line_numbers: true" => '<span class="line-num">',
    "embed_mixins: true" => "method-i-count",
    "autolink_excluded_words: [Cart]" => "<p>Sells **fine tea**, not a Cart.",
    "charset: ISO-8859-1" => '<meta charset="ISO-8859-1">',
    "locale_name: fr" => '<html lang="fr">',
    "footer_content: { Shop: { Tea: tea.html } }" => '<a href="./tea.html">Tea</a>',
  }.freeze

  def teardown = @folders.to_a.each { FileUtils.rm_rf(it) }

  WRITTEN.each do |option, html|
    define_method(:"test_writes_what_rdoc_does_with_#{option[/\w+/]}") do
      assert_includes page(option), html
      refute_includes page(""), html
    end
  end

  def test_warns_of_a_reference_that_leads_nowhere_unless_the_options_say_not_to
    unchecked = { settings: "check-links #false\n", files: { "lib/shop.rb" => "# See rdoc-ref:Nowhere for more.\nclass Shop\nend\n" } }

    assert_output("Shop.html: `rdoc-ref:Nowhere` can't be resolved for `Nowhere`\n") { build(trunk: "", **unchecked) }
    assert_silent { build(trunk: "warn_missing_rdoc_ref: false", **unchecked) }
  end

  def test_builds_each_version_with_its_own_options
    public = build(releases: { "v1.0.0" => "show_hash: true\n", "v1.1.0" => "" }, trunk: "line_numbers: true\n")
    found = %w[v1.0 v1.1 trunk].to_h { |folder| [folder, File.read(File.join(public, folder, "Shop.html")).then { [it.include?("<code>#open</code>"), it.include?('<span class="line-num">')] }] }

    assert_equal({ "v1.0" => [true, false], "v1.1" => [false, false], "trunk" => [false, true] }, found)
  end

  def test_titles_the_pages_of_each_version_with_its_own_title
    public = build(releases: { "v1.0.0" => "title: Tea\n" }, trunk: "title: Tea and Cups\n")

    assert_equal ["class Shop - Tea v1.0.0", "class Shop - Tea and Cups trunk"], %w[v1.0 trunk].map { title(public, "#{it}/Shop.html") }
    assert_includes File.read(File.join(public, "index.html")), "<title>Tea and Cups documentation</title>"
    assert_match %r{class="navbar-brand">\s*Tea and Cups\s*</a>}, File.read(File.join(public, "trunk/Shop.html"))
  end

  def test_titles_the_pages_of_a_version_without_a_title_with_trunk_s = assert_equal("class Shop - Tea v1.0.0", quietly(releases: { "v1.0.0" => "" }, trunk: "title: Tea\n").then { title(it, "v1.0/Shop.html") })

  def test_titles_every_page_with_the_name_in_the_settings_whatever_the_options_give = assert_equal "class Shop - Shop trunk", title(quietly(settings: "name \"Shop\"\n", trunk: "title: Tea\n"), "trunk/Shop.html")

  def test_opens_each_version_with_its_own_main_page
    public = build(releases: { "v1.0.0" => "main_page: guides/start.rdoc\n", "v1.1.0" => "main_page: guides/gone.rdoc\n" }, trunk: "main_page: doc/tea.rdoc\n")

    assert_equal ["Start", "Shop", "Tea"], %w[v1.0 v1.1 trunk].map { first_heading(public, "#{it}/index.html") }
    assert_equal "Start", first_heading(public, "v1.0/guides/start_rdoc.html")
  end

  def test_opens_every_version_with_the_main_page_in_the_settings_where_the_version_has_it
    options = "main_page: guides/start.rdoc\n"

    assert_equal "Tea", first_heading(quietly(settings: "main-page \"doc/tea.rdoc\"\n", trunk: options), "trunk/index.html")
    assert_equal "Start", first_heading(quietly(settings: "main-page \"doc/gone.rdoc\"\n", trunk: options), "trunk/index.html")
  end

  # A site has each version in a folder, where rdoc has one version at the root.
  def test_gives_the_pages_of_each_version_their_addresses_under_the_root_in_its_options
    public = quietly(releases: { "v1.0.0" => "canonical_root: https://example.com/old\n", "v1.1.0" => "" }, trunk: "canonical_root: https://example.com/docs/\n")

    assert_equal ["https://example.com/old/v1.0/Shop.html", nil, "https://example.com/docs/trunk/Shop.html"], %w[v1.0 v1.1 trunk].map { canonical(public, "#{it}/Shop.html") }
    assert_equal "https://example.com/docs/trunk/index.html", canonical(public, "trunk/index.html")
  end

  def test_gives_the_pages_of_the_latest_folder_their_addresses_there = assert_equal "https://example.com/latest/Shop.html", canonical(quietly(releases: { "v1.0.0" => "canonical_root: https://example.com\n" }, trunk: ""), "latest/Shop.html")

  def test_gives_trunk_at_the_root_the_addresses_that_rdoc_does = assert_equal "https://example.com/Shop.html", canonical(quietly(settings: "root \"trunk\"\n", trunk: "canonical_root: https://example.com\n"), "Shop.html")

  def test_gives_every_page_its_address_under_the_root_in_the_settings_whatever_the_options_give = assert_equal "https://example.org/trunk/Shop.html", canonical(quietly(settings: "canonical-root \"https://example.org\"\n", trunk: "canonical_root: https://example.com\n"), "trunk/Shop.html")

  # As rdoc --copy-files does. In .rdoc_options, RDoc 8.1.0 looks for a relative
  # path in the output folder.
  def test_copies_the_files_of_each_version_that_its_options_copy
    public = quietly(releases: { "v1.0.0" => "static_path: [static, ./doc/tea.rdoc]\n" }, trunk: "static_path: [static/img]\n")

    assert_equal %w[CNAME img/logo.png tea.rdoc], copied(public, "v1.0")
    assert_equal %w[logo.png], copied(public, "trunk")
    assert_equal "A logo.\n", File.read(File.join(public, "v1.0/img/logo.png"))
  end

  def test_copies_no_file_that_the_settings_exclude = assert_equal %w[CNAME], copied(quietly(settings: "exclude \"static/img\"\n", trunk: "static_path: [static, static/img/logo.png]\n"), "trunk")

  def test_builds_a_version_without_the_files_that_its_options_copy = assert_empty copied(quietly(trunk: "static_path: [stat, gone.png, ../static]\n"), "trunk")

  # What rdoc --page-dir guides writes for these files.
  def test_puts_the_pages_of_the_folder_in_the_options_at_the_root_of_the_docs
    public = quietly(trunk: "page_dir: guides\n")

    assert_equal %w[howto/pay_rdoc.html start_rdoc.html], pages_of(public, "trunk").grep(/start_|pay_/)
  end

  def test_links_the_pages_of_that_folder_by_their_names_in_it_and_in_the_project
    public = quietly(trunk: "page_dir: guides\n", settings: "section \"Guides\" path=\"guides/**\"\n")

    assert_equal [%w[howto/pay_rdoc.html pay], %w[start_rdoc.html start.rdoc]], links(public, "README_rdoc.html")
    assert_equal [%w[howto/pay_rdoc.html howto/pay.rdoc], %w[howto/pay_rdoc.html pay]], links(public, "start_rdoc.html")
    assert_equal [%w[../start_rdoc.html start]], links(public, "howto/pay_rdoc.html")
  end

  def test_keeps_the_folder_of_a_page_whose_short_address_another_page_has
    public = quietly(trunk: "page_dir: guides\n", files: { "guides/README.rdoc" => "= Guides\n" })

    assert_equal %w[Shop Guides], %w[trunk/README_rdoc.html trunk/guides/README_rdoc.html].map { first_heading(public, it) }
  end

  def test_opens_the_docs_with_a_main_page_in_that_folder
    public = quietly(trunk: "page_dir: guides\nmain_page: start.rdoc\n")

    assert_equal "Start", first_heading(public, "trunk/index.html")
    assert_equal [%w[howto/pay_rdoc.html howto/pay.rdoc], %w[howto/pay_rdoc.html pay]], links(public, "index.html")
  end

  def test_builds_a_release_whose_options_rdoc_can_t_read_with_rdoc_s_defaults_and_says_so
    public = build(releases: { "v1.0.0" => "exclude:\n- !ruby/regexp /tea/\nshow_hash: true\n" }, trunk: "")

    assert_includes File.read(File.join(public, "v1.0/Shop.html")), "<code>open</code>"
    assert_equal ["rdoculous: v1.0.0: leaving out RDoc's options, since RDoc can't read .rdoc_options: Tried to load unspecified class: Regexp\n"], @err.string.lines.grep(/leaving out/)
  end

  def test_stops_at_options_of_trunk_that_rdoc_can_t_read = assert_equal "RDoc can't read .rdoc_options: Tried to load unspecified class: Regexp", assert_raises(RDoculous::Error) { build(trunk: "exclude:\n- !ruby/regexp /tea/\n") }.message

  def test_writes_utf_8_whatever_encoding_the_options_give = assert_includes page("encoding: ISO-8859-1\ncharset: ISO-8859-1\n"), '<meta charset="UTF-8">'

  # A temporary folder has a name such as /tmp or /var.
  def test_leaves_out_what_the_options_exclude_by_the_path_from_the_project_s_root = assert_equal pages("") - %w[Cart.html Counting.html Shop.html], pages("exclude: [shop, tmp, var]\npage_dir: lib\n")

  # RDoc warns that it needs a gem when it finds a file of translations.
  def test_reads_no_file_of_the_current_folder_for_an_option = Dir.mktmpdir do |folder|
    FileUtils.mkdir_p(File.join(folder, "locale"))
    File.write(File.join(folder, "locale/fr.po"), "")

    Dir.chdir(folder) { assert_silent { build(trunk: "locale_name: fr\n") } }
  end

  def test_builds_its_theme_whatever_generator_the_options_give_and_says_so
    assert_equal pages(""), pages("generator_name: sdoc\n")
    assert_equal ["rdoculous: trunk: leaving out generator_name: sdoc in .rdoc_options, since RDoculous has themes of its own\n"], @err.string.lines.grep(/leaving out/)
  end

  def test_reads_the_options_of_a_folder_that_git_can_t_read = Dir.mktmpdir do |folder|
    with_options("show_hash: true\n").each { |path, text| File.join(folder, path).then { FileUtils.mkdir_p(File.dirname(it)) && File.write(it, text) } }
    checkout = RDoculous::FolderCheckout.new(root: folder, output: File.join(folder, "public"), reason: "")
    RDoculous::Site.new(project: RDoculous::Project.of(checkout), output: RDoculous::OutputFolder.new(File.join(folder, "public")), console: RDoculous::NoConsole::NONE).build

    assert_includes File.read(File.join(folder, "public/trunk/Shop.html")), "<code>#open</code>"
  end

  private def title(public, page) = File.read(File.join(public, page))[%r{<title>(.*)</title>}, 1]

  private def pages_of(public, folder) = Dir.glob("**/*.html", base: File.join(public, folder)).sort

  private def links(public, page) = File.read(File.join(public, "trunk", page))[%r{<main.*?</main>}m].scan(/<a href="([^"#]*(?:start|pay)[^"]*)">([^<]*)/).sort

  private def copied(public, folder) = %w[CNAME img/logo.png logo.png tea.rdoc].select { File.exist?(File.join(public, folder, it)) }

  private def canonical(public, page) = File.read(File.join(public, page))[/<link rel="canonical" href="([^"]*)">/, 1]

  private def first_heading(public, page) = File.read(File.join(public, page))[%r{<main.*?<h1[^>]*>(.*?)</h1>}m, 1].gsub(/<[^>]*>/, "")

  private def pages(options) = pages_of(quietly(trunk: options), "trunk")

  private def page(options) = File.read(File.join(quietly(trunk: options), "trunk/Shop.html"))

  # Without RDoc's warning of a reference that leads nowhere.
  private def quietly(**) = capture_io { @built = build(**) }.then { @built }

  private def build(trunk:, releases: {}, settings: "", files: {})
    repository = Repository.new
    releases.each { |tag, options| repository.write(with_options(options)).commit(tag:) }
    repository.write({ **with_options(trunk), **files, RDoculous::SettingsFile::PATH => settings }).commit
    parent = Dir.mktmpdir("rdoculous-options-test-")
    (@folders ||= []).push(repository.root, parent)
    File.join(parent, "public").tap { site(repository.root, it).build }
  end

  private def with_options(options) = { **FILES, ".rdoc_options" => options }

  private def site(root, output) = RDoculous::Site.new(project: RDoculous::Project.of(RDoculous::Checkout.at(root, output: "doc")), output: RDoculous::OutputFolder.new(output), console: RDoculous::Console.new(out: StringIO.new, err: @err = StringIO.new))
end
