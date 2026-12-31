# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require_relative "../test_helper"
require_relative "../support/cart_source"
require_relative "../support/repository"

class CheckLinksTest < Minitest::Test
  BROKEN = { "README.md" => "# Shop\n\nRead [the guide](doc/gide.md) and [the install](doc/guide.md#instal).\n", "doc/guide.md" => "# Guide\n\n## Install\n" }.freeze

  TEST_LINK = { "README.md" => "# Shop\n", "doc/contributors/e2e.md" => "# End to end\n\nSee [the test](../../test/cli/new_test.rb).\n", "test/cli/new_test.rb" => "puts 1\n" }.freeze

  def setup = @repository = Repository.new.write(BROKEN).commit

  def teardown = @repository.delete

  def test_stops_a_build_on_a_broken_link_without_a_settings_file
    status, err = build

    assert_equal 1, status
    assert_equal ["rdoculous: trunk/index.html links to doc/gide.md, which leads nowhere", "rdoculous: trunk/index.html links to doc/guide_md.html#instal, which leads nowhere"], err.lines(chomp: true).last(2)
  end

  def test_stops_a_build_on_a_broken_link_when_the_settings_turn_the_check_on
    settings("check-links #true\n")

    assert_equal 1, build.first
  end

  def test_leaves_the_output_folder_as_it_was_when_a_link_is_broken
    settings("check-links #false\n")
    build
    File.write(File.join(output, "trunk", "earlier.html"), "From the build before.")
    settings("// No settings.\n")
    build

    assert_equal "From the build before.", File.read(File.join(output, "trunk", "earlier.html"))
  end

  def test_builds_a_site_with_a_broken_link_when_the_settings_turn_the_check_off
    settings("check-links #false\n")

    assert_equal 0, build.first
    assert_path_exists File.join(output, "trunk", "index.html")
  end

  def test_reaches_a_footnote_by_any_name_and_gets_back
    @repository.write("README.md" => "# Shop\n\nOne[^1], two[^issue], two again[^issue], and three[^Größe].\n\n[^1]: A.\n[^issue]: B.\n[^Größe]: C.\n").commit

    assert_empty broken_links
    assert_equal 0, build.first
  end

  def test_builds_a_site_whose_links_all_lead_somewhere
    @repository.write("README.md" => "# Shop\n\nRead [the guide](doc/guide.md) and [the install](doc/guide.md#install).\n").commit

    assert_equal 0, build.first
  end

  GONE = {
    "README.md" => "# Shop\n\n![gone](gone.png) ![there](there.png) ![root](/root.png) <picture><source srcset=\"there.png 1x,wide.png 2x\"><img src=\"raw.png\"></picture>\n",
    "docs/notes.rdoc" => "rdoc-image:gone.png and {a chart}[chart.png]\n",
    "lib/shop.rb" => "# Shows rdoc-image:gone.png and rdoc-image:/website.png, and reads files[*.png].\nmodule Shop\nend\n",
    "Gemfile" => "rdoc-image:gone.png\n",
    "there.png" => "PNG\x00",
  }.freeze

  def test_stops_a_build_at_each_image_that_isn_t_on_the_site_in_every_version
    @repository.write(GONE).commit(tag: "v1.0.0")
    status, err = build
    readme = %w[./gone.png ./root.png ./wide.png ./raw.png]
    shown = { "README_md" => readme, "Shop" => %w[gone.png], "docs/notes_rdoc" => %w[gone.png], "index" => readme }

    assert_equal 1, status
    assert_equal %w[trunk v1.0].flat_map { |version| shown.flat_map { |page, images| images.map { "rdoculous: #{version}/#{page}.html shows #{it}, which leads nowhere" } } }, err.lines(chomp: true).grep(/shows/)
  end

  def test_builds_a_site_that_lacks_an_image_when_the_settings_turn_the_check_off
    settings("check-links #false\n")
    @repository.write(GONE).commit

    assert_equal 0, build.first
  end

  LOOKALIKE = { "README.md" => "# Shop\n", "lib/shop.rb" => "# Reads row[i] and heap[i/2].\nmodule Shop\nend\n" }.freeze

  def test_builds_a_site_with_text_that_only_looks_like_a_link_and_says_nothing_of_it
    @repository.write(LOOKALIKE).commit(tag: "v1.0.0")
    status, err = build

    assert_equal 0, status
    refute_includes err, "row[i]"
    assert_includes File.read(File.join(output, "trunk", "Shop.html")), %(<p>Reads <a href="i">row</a> and <a href="i/2">heap</a>.</p>)
  end

  def test_stops_a_build_with_the_broken_links_alone
    @repository.write(LOOKALIKE.merge("README.md" => "# Shop\n\nSee [the guide](gide.md).\n", "docs/notes.rdoc" => "See {the till}[till].\n")).commit
    status, err = build

    assert_equal 1, status
    assert_equal ["trunk/README_md.html links to ./gide.md, which leads nowhere", "trunk/docs/notes_rdoc.html links to till, which leads nowhere", "trunk/index.html links to ./gide.md, which leads nowhere"], err.lines(chomp: true).last(3).map { it.delete_prefix("rdoculous: ") }
    refute_includes err, "row[i]"
  end

  REFERENCE = { "README.rdoc" => "= Shop\n\nSee rdoc-ref:Counter for more.\n", "lib/shop.rb" => "# See rdoc-ref:Shop and {the till}[rdoc-ref:Shop::Till].\nmodule Shop\nend\n" }.freeze

  def test_stops_a_build_at_a_reference_that_rdoc_finds_nothing_for
    without_readme.write(REFERENCE).commit

    assert_equal ["trunk/README_rdoc.html links to rdoc-ref:Counter", "trunk/Shop.html links to rdoc-ref:Shop::Till", "trunk/index.html links to rdoc-ref:Counter"], broken_links.map { it[/rdoculous: (.*), which/, 1] }
  end

  def test_passes_over_such_a_reference_in_each_version_whose_options_turn_rdoc_s_warning_off
    quiet = { ".rdoc_options" => "warn_missing_rdoc_ref: false\n" }
    without_readme.write(REFERENCE.merge(quiet)).commit(tag: "v1.0.0")

    assert_equal [0, 0], build.then { |status, err| [status, err.scan("rdoc-ref").size] }

    @repository.write(".rdoc_options" => "").commit

    assert_equal %w[trunk], broken_links.map { it[/rdoculous: (\w+)/, 1] }.uniq
  end

  def test_finds_a_link_whose_percent_sign_starts_no_escape
    @repository.write("README.md" => "# Shop\n", "lib/shop.rb" => "# Reads {the row}[i%size].\nmodule Shop\nend\n").commit

    assert_equal ["rdoculous: trunk/Shop.html links to i%size, which leads nowhere"], broken_links
  end

  def test_builds_a_site_with_code_that_rdoc_reads_as_a_link_in_a_file_of_plain_text
    @repository.write("README.md" => "# Shop\n", "README.adoc" => "Takes ENV['rack'].\n").commit

    assert_equal 0, build.first
    assert_equal %(<p>Takes <a href="&#39;rack&#39;">ENV</a>.</p>), File.read(File.join(output, "trunk", "README_adoc.html"))[/<p>Takes.*/]
  end

  def test_finds_a_link_to_an_id_a_class_page_doesn_t_have
    @repository.write("README.md" => "# Shop\n\nSee [the price](Shop/Cart.html#method-i-price) and [the cost](Shop/Cart.html#method-i-cost).\n", "lib/shop/cart.rb" => CartSource::RUBY).commit

    assert_equal %w[README_md index].map { "rdoculous: trunk/#{it}.html links to Shop/Cart.html#method-i-cost, which leads nowhere" }, broken_links
  end

  def test_finds_a_link_to_a_heading_of_an_rdoc_page_that_isn_t_there
    @repository.write("README.md" => "# Shop\n\nSee [setup](doc/notes.rdoc#label-Setup) and [usage](doc/notes.rdoc#label-Usage).\n", "doc/notes.rdoc" => "= Setup\n\nText.\n").commit

    assert_equal %w[README_md index].map { "rdoculous: trunk/#{it}.html links to doc/notes_rdoc.html#label-Usage, which leads nowhere" }, broken_links
  end

  # RDoc links each of these to a heading that the page has.
  RIGHT = "Shop@Big+prices, Shop@Money-off+days, Shop@Opening+hours, Shop.pay@Gift+cards, Till@Small+change, README@Set+up, README.md@Set+up, docs/guide.md@Set+up, docs/notes.rdoc@Set+up, and Shop@Big+prices again"

  HEADED = {
    "README.md" => "# Shop\n\n## Set up\n",
    "docs/guide.md" => "# Guide\n\n## Set up\n",
    "docs/notes.rdoc" => "= Notes\n\n== Set up\n",
    "lib/shop.rb" => "# See #{RIGHT}.\n#\n# == Big prices\n#\n# == Money-off days\nmodule Shop\n  # :section: Opening hours\n\n  # == Gift cards\n  def self.pay = nil\n\n  # == Small change\n  class Till\n  end\nend\n",
  }.freeze

  LED = "Shop.html#module-shop-big-prices Shop.html#module-shop-money-off-days Shop.html#opening-hours Shop.html#method-c-pay-gift-cards Shop/Till.html#class-shop-till-small-change index.html#set-up index.html#set-up docs/guide_md.html#set-up docs/notes_rdoc.html#set-up Shop.html#module-shop-big-prices".split.freeze

  def test_leads_a_name_with_a_heading_to_that_heading_of_its_page
    @repository.write(HEADED).commit

    assert_equal 0, build.first
    assert_equal LED, File.read(File.join(output, "trunk", "Shop.html")).scan(/<a href="([^"]*)">[^<]* at </).flatten
  end

  def test_stops_a_build_at_a_name_with_a_heading_that_its_page_doesn_t_have
    @repository.write(HEADED.merge("lib/shop.rb" => "#{HEADED['lib/shop.rb']}\n# See README@No+such+heading.\nmodule Stall\nend\n")).commit

    assert_equal ["rdoculous: trunk/Stall.html links to index.html#no-such-heading, which leads nowhere"], broken_links
  end

  def test_says_nothing_of_a_name_that_only_looks_like_a_link_with_a_heading
    @repository.write("README.md" => "# Shop\n", "lib/shop.rb" => "# Reads Shop@v7, Shop@my-branch, and <tt>Shop@Nowhere</tt>.\nmodule Shop\nend\n").commit
    status, err = build

    assert_equal 0, status
    refute_includes err, "Shop@"
  end

  def test_leads_each_form_of_rdoc_s_links_in_a_comment_to_a_heading_of_a_markdown_file
    @repository.write("README.md" => "# Shop\n", "docs/guide.md" => "# Guide\n\n## Set up\n", "lib/shop.rb" => "# See {set up}[docs/guide.md#set-up], docs/guide.md@Set+up, and {it}[link:docs/guide_md.html#label-Set+up].\nmodule Shop\nend\n").commit

    assert_equal 0, build.first
    assert_equal %w[set-up set-up label-Set+up], File.read(File.join(output, "trunk", "Shop.html")).scan(%r{href="docs/guide_md\.html#([^"]*)"}).flatten
    assert_includes File.read(File.join(output, "trunk", "docs/guide_md.html")), %(<a id="label-Set+up" name="set-up" class="legacy-anchor"></a>\n<h2 )
  end

  def test_leads_each_form_of_rdoc_s_links_in_a_comment_to_a_file_of_any_name
    @repository.write("README.md" => "# Shop\n", "docs/c#.md" => "# The language\n\n## Set up\n", "lib/shop.rb" => "module Shop\n  # See {A}[../docs/c%23.md], {B}[/docs/c%23.md], and {C}[rdoc-ref:docs/c#.md@Set+up].\n  class Cart\n  end\nend\n").commit

    assert_equal 0, build.first
    assert_equal %w[../docs/c%23_md.html ../docs/c%23_md.html ../docs/c%23_md.html#set-up], File.read(File.join(output, "trunk", "Shop/Cart.html")).scan(%r{<a href="([^"]*)">[ABC]</a>}).flatten
  end

  def test_leads_the_links_of_a_main_page_from_its_folder_whatever_it_is_called
    settings(%(main-page "why #1/README.md"\n))
    @repository.write("README.md" => "# Shop\n", "why #1/README.md" => "# Org\n\n[The guide](guide.md) ![A chart](chart.png)\n", "why #1/guide.md" => "# Guide\n", "why #1/chart.png" => "PNG\x00").commit

    assert_equal 0, build.first
    assert_equal %w[why%20%231/guide_md.html why%20%231/chart.png], File.read(File.join(output, "trunk", "index.html"))[%r{<main.*</main>}m].scan(/(?:href|src)="(why[^"]*)"/).flatten
    assert_path_exists File.join(output, "trunk", "why #1/chart.png")
  end

  def test_leads_an_address_from_the_root_in_a_comment_to_the_project_s_file_or_else_as_rdoc_does
    settings(%(exclude "old.html"\n))
    @repository.write("README.md" => "# Shop\n", "docs/guide.md" => "# Guide\n", "docs/chart.png" => "PNG\x00", "old.html" => "Old", "lib/shop.rb" => "module Shop\n  # {A}[/about.html] {B}[/old.html] {C}[/docs/guide.md] rdoc-image:/docs/chart.png\n  class Cart\n  end\nend\n").commit

    assert_equal 0, build.first
    assert_equal %w[/about.html /old.html ../docs/guide_md.html ../docs/chart.png], File.read(File.join(output, "trunk", "Shop/Cart.html"))[%r{<p><a.*?</p>}m].scan(/(?:href|src)="([^"]*)"/).flatten
    assert_equal "PNG\x00", File.read(File.join(output, "trunk", "docs/chart.png"))
  end

  def test_finds_a_link_in_a_comment_to_a_heading_that_a_markdown_file_doesn_t_have
    @repository.write("README.md" => "# Shop\n", "docs/guide.md" => "# Guide\n", "lib/shop.rb" => "# See {set up}[docs/guide.md#set-up].\nmodule Shop\nend\n").commit

    assert_equal ["rdoculous: trunk/Shop.html links to docs/guide_md.html#set-up, which leads nowhere"], broken_links
  end

  def test_finds_a_link_in_raw_html_and_reaches_an_id_in_it
    @repository.write("README.md" => %(# Shop\n\n<a name="here"></a> [here](#here) <a href="gone.html">gone</a>\n)).commit

    assert_equal %w[README_md index].map { "rdoculous: trunk/#{it}.html links to ./gone.html, which leads nowhere" }, broken_links
  end

  def test_finds_a_link_in_the_page_of_an_example
    @repository.write("README.md" => "# Shop\n", RDoculous::SettingsFile::PATH => %(section path="examples/**"\n), "examples/cart/README.md" => "# Cart\n\n[gone](gone.md)\n", "examples/cart/app.rb" => "puts 1\n").commit

    assert_equal ["rdoculous: trunk/examples/cart/README_md.html links to ./gone.md, which leads nowhere"], broken_links
  end

  def test_leads_a_link_to_a_source_file_that_no_section_gives_a_page_to_a_copy_of_it
    @repository.write(TEST_LINK).commit

    assert_equal 0, build.first
    assert_equal '<p>See <a href="../../test/cli/new_test.rb">the test</a>.</p>', File.read(File.join(output, "trunk", "doc/contributors/e2e_md.html"))[%r{<p>See .*?</p>}]
    assert_equal "puts 1\n", File.read(File.join(output, "trunk", "test/cli/new_test.rb"))
  end

  def test_leads_a_link_to_a_markdown_file_that_the_build_doesn_t_read_to_a_copy_of_it
    @repository.write("README.md" => "# Shop\n", "doc/guide.md" => "# Guide\n\nSee [the tests](../test/README.md).\n", "test/README.md" => "# Tests\n").commit

    assert_equal 0, build.first
    assert_equal '<p>See <a href="../test/README.md">the tests</a>.</p>', File.read(File.join(output, "trunk", "doc/guide_md.html"))[%r{<p>See .*?</p>}]
    assert_equal "# Tests\n", File.read(File.join(output, "trunk", "test/README.md"))
  end

  # A file system that ignores case, as on macOS and Windows, can't have both
  # README.md and README.MD.
  def test_leads_a_link_to_a_markdown_file_whose_extension_is_in_capitals_to_its_page
    @repository.delete
    @repository = Repository.new
    settings(%(main-page "doc/guide.md"\n))
    @repository.write("README.MD" => "# Shop\n", "doc/guide.md" => "# Guide\n\nSee [the README](../README.MD).\n").commit

    assert_equal 0, build.first
    assert_equal '<p>See <a href="../README_MD.html">the README</a>.</p>', File.read(File.join(output, "trunk", "doc/guide_md.html"))[%r{<p>See .*?</p>}]
    refute_path_exists File.join(output, "trunk", "README.MD")
  end

  def test_stops_a_build_at_a_link_to_a_source_file_the_version_doesn_t_have
    @repository.write(TEST_LINK.except("test/cli/new_test.rb")).commit

    assert_equal ["rdoculous: trunk/doc/contributors/e2e_md.html links to ../../test/cli/new_test.rb, which leads nowhere"], broken_links
  end

  def test_leads_a_link_to_a_source_file_to_the_page_its_section_gives_it
    settings(%(section "Tests" path="test/**" with-files="rb,sh"\n))
    @repository.write(TEST_LINK.merge("doc/contributors/e2e.md" => "# End to end\n\nSee [the test](../../test/cli/new_test.rb) and [its script](../../test/cli/run.sh).\n", "test/cli/run.sh" => "echo\n")).commit

    assert_equal 0, build.first
    assert_equal '<p>See <a href="../../test/cli/new_test_rb.html">the test</a> and <a href="../../test/cli/run_sh.html">its script</a>.</p>', File.read(File.join(output, "trunk", "doc/contributors/e2e_md.html"))[%r{<p>See .*?</p>}]
    refute_path_exists File.join(output, "trunk", "test/cli/run.sh")
  end

  def test_names_every_page_with_the_name_in_the_settings
    settings(%(name "The Shop"\ncheck-links #false\n))
    build

    assert_includes File.read(File.join(output, "trunk", "index.html")), "<title>The Shop trunk</title>"
    assert_includes File.read(File.join(output, "index.html")), "<title>The Shop documentation</title>"
  end

  def test_stops_before_building_on_settings_that_don_t_match_the_schema
    settings("check-links yes\n")

    assert_equal [1, "rdoculous: .config/rdoculous/config.kdl:1: check-links takes a boolean, not yes\n"], build
    refute_path_exists output
  end

  private def without_readme
    @repository.delete
    @repository = Repository.new
  end

  private def settings(text) = @repository.write(RDoculous::SettingsFile::PATH => text)

  private def broken_links = quietly.last.lines(chomp: true).grep(/leads nowhere/)

  # RDoc prints its warnings on Ruby's own streams.
  private def quietly
    result = [0, ""]
    capture_io { result = build }
    result
  end

  private def output = File.join(@repository.root, "tmp", "site")

  private def build
    err = StringIO.new
    status = RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root).run(["build"])
    [status, err.string]
  end
end
