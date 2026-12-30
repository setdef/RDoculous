# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

# RDoc takes options from the environment too, before those of its command line.
class RDocOptTest < Minitest::Test
  FILES = {
    "README.md" => "# Shop\n",
    "guides/start.rdoc" => "= Start\n",
    "guides/end.rdoc" => "= End\n",
    "lib/shop.rb" => "# The shop.\nclass Shop\nend\n",
    "lib/shop.rb.orig" => "The old shop.\n",
    "test/shop_test.rb" => "# The test.\nclass ShopTest\nend\n",
    "vendor/cup.rb" => "# A cup.\nclass Cup\nend\n",
  }.freeze

  LEFT_OUT = [
    "--ri in RDOCOPT, since a site's pages are in HTML",
    "--encoding ISO-8859-1 in RDOCOPT, since a site's pages are in UTF-8",
    "--pipe in RDOCOPT, since a build writes a site",
    "--dry-run in RDOCOPT, since a build writes a site",
    "--coverage-report in RDOCOPT, since a build writes a site",
    "--server in RDOCOPT, since a build writes a site",
    "--write-options in RDOCOPT, since a build writes a site",
  ].freeze

  def setup
    @before = ENV["RDOCOPT"]
    @repository = Repository.new.write(FILES).commit(tag: "v1.0.0")
  end

  def teardown
    ENV["RDOCOPT"] = @before
    @repository.delete
  end

  # The folder above has the name of each repository of the tests.
  def test_leaves_out_what_exclude_matches_from_the_project_s_root_in_every_version
    build("--exclude vendor -x rdoculous-test")

    assert_equal [%w[Shop.html], %w[Shop.html]], [classes("trunk"), classes("v1.0")]
  end

  def test_documents_the_tests_and_the_backups_when_the_options_say_so
    build("--no-skipping-tests --no-apply-default-exclude")

    assert_equal %w[Cup.html Shop.html ShopTest.html], classes("trunk")
    assert_path_exists path("trunk/lib/shop_rb_orig.html")
  end

  def test_opens_the_docs_with_the_main_page_in_the_options = build("--main guides/start.rdoc").then { assert_equal "Start", heading }

  def test_opens_the_docs_with_the_main_page_in_the_settings_whatever_the_options_give
    build("--main guides/start.rdoc", "main-page \"guides/end.rdoc\"\n")

    assert_equal "End", heading
  end

  def test_puts_the_pages_of_the_folder_in_the_options_at_the_root_of_the_docs = build("--page-dir guides").then { assert_path_exists path("trunk/start_rdoc.html") }

  # The counts are all that a build prints on standard output.
  def test_prints_no_counts_when_the_options_ask_for_quiet
    build("--quiet")

    assert_empty @out.string
    assert_match(/^rdoculous: building trunk\n.*^rdoculous: wrote the site to /m, @err.string)
  end

  def test_prints_the_counts_without_quiet = build("--show-hash").then { assert_match(/^Classes: +2 /, @out.string) }

  def test_prints_what_rdoc_says_of_an_option_that_it_doesn_t_know_once_for_all_versions
    assert_output(nil, "invalid options: --tea\n(invalid options are ignored)\n") { build("--tea") }
    assert_silent { build("--tea --quiet") }
  end

  # RDoc reads the variable as the start of its command line, where the option
  # would take an argument of RDoculous's.
  def test_ignores_an_option_without_its_value_at_the_end_as_rdoc_does
    assert_output(nil, "invalid options: --main\n(invalid options are ignored)\n") { build("--main") }
    assert_equal "class Shop - #{File.basename(@repository.root)} trunk", title
  end

  def test_stops_with_rdoc_s_reason_at_an_option_or_a_value_that_it_refuses
    assert_equal "rdoculous: RDoc refuses an option in RDOCOPT: invalid argument: --format nope\n", stopped("--format nope")
    assert_equal "rdoculous: RDoc refuses an option in RDOCOPT: premature end of char-class: /[/\n", stopped("--exclude [")
  end

  def test_stops_at_an_option_that_ends_rdoc_before_it_reads_a_file = ["--help", "--version", "--no-ignore-invalid --tea"].each { assert_ended(it) }

  def test_builds_the_site_without_what_it_can_t_follow_and_says_so_once_for_all_versions
    build("--ri --encoding ISO-8859-1 --pipe --dry-run --coverage-report --server --write-options")

    assert_equal LEFT_OUT.map { "rdoculous: leaving out #{it}\n" }, @err.string.lines.grep(/leaving out/)
    assert_equal [%w[Cup.html Shop.html], %w[Cup.html Shop.html]], [classes("trunk"), classes("v1.0")]
    assert_match(/charset="UTF-8"/i, File.read(path("trunk/Shop.html")))
  end

  def test_titles_the_pages_with_the_title_in_the_options = build("--title Tea").then { assert_equal "class Shop - Tea trunk", title }

  def test_titles_the_pages_with_the_name_in_the_settings_whatever_the_options_give = build("--title Tea", "name \"Cups\"\n").then { assert_equal "class Shop - Cups trunk", title }

  private def build(options, settings = "")
    @repository.write(RDoculous::SettingsFile::PATH => settings)

    assert_equal 0, run_build(options), @err.string
  end

  # What a build that stops says, when it has left the site from before alone.
  private def stopped(options)
    build("")
    before = site

    assert_equal 1, run_build(options), @err.string
    assert_equal before, site
    @err.string
  end

  # RDoc prints what it has to say, and then exits.
  private def assert_ended(options)
    said = nil
    capture_io { said = stopped(options) }

    assert_equal "rdoculous: wrote no site, since an option in RDOCOPT ends rdoc before it reads a file, as --help and --version do\n", said, options
  end

  private def run_build(options)
    ENV["RDOCOPT"] = options
    @out = StringIO.new
    @err = StringIO.new
    RDoculous::CommandLine.new(out: @out, err: @err, folder: @repository.root).run(%w[build])
  end

  private def site = Dir.glob("**/*", base: path(""), sort: true).to_h { [it, File.file?(path(it)) && File.binread(path(it))] }

  private def path(file) = File.join(@repository.root, "tmp/site", file)

  private def classes(folder) = %w[Cup.html Shop.html ShopTest.html].select { File.exist?(path("#{folder}/#{it}")) }

  private def title = File.read(path("trunk/Shop.html"))[%r{<title>(.*)</title>}, 1]

  private def heading = File.read(path("trunk/index.html"))[%r{<main.*?<h1[^>]*>(.*?)</h1>}m, 1].gsub(/<[^>]*>/, "")
end
