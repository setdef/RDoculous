# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../test_helper"

class LinkCheckTest < Minitest::Test
  def setup = @site = Dir.mktmpdir("rdoculous-link-check-test-")

  def teardown = FileUtils.rm_rf(@site)

  def test_passes_links_that_reach_their_pages_headings_and_files = write(
    "index.html" => %(<a href="trunk/">Trunk</a> <a href="https://example.com/x">Web</a> <a href="/elsewhere.html">Root</a>),
    "trunk/index.html" => %(<h1 id="shop">Shop</h1><a href="doc/guide.html#install">Install</a> <a href="#shop">Top</a> <a href="../index.html">Versions</a>),
    "trunk/doc/guide.html" => %(<h2 id="install">Install</h2><img src="chart.png"><a href="chart.png">Chart</a> <a href="#">Top</a>),
    "trunk/doc/chart.png" => "A chart."
  ) { assert_empty check.broken }

  def test_finds_a_link_to_a_page_that_isn_t_there = write("trunk/index.html" => %(<a href="doc/gide.html">Guide</a>)) do
    assert_equal ["trunk/index.html links to doc/gide.html, which leads nowhere"], check.broken
  end

  def test_passes_images_whose_files_the_site_has_and_those_on_another_site = write(
    "trunk/doc/guide.html" => %(<img src="a%20chart.png?raw=true#gh-dark-mode-only" srcset="../logo.svg 2x"><img src="https://example.com/a.png"><img src="//example.com/a.png"><img src="/a.png"><img src="data:image/gif;base64,AA==">),
    "trunk/doc/a chart.png" => "A chart.",
    "trunk/logo.svg" => "A logo."
  ) { assert_empty check.broken }

  def test_finds_each_image_whose_file_the_site_doesn_t_have = write("trunk/index.html" => %(<img src="gone.png" srcset="chart.png 1x, wide.png 2x"><img src="doc"><img src="../../secret.png">), "trunk/chart.png" => "", "trunk/doc/index.html" => "") do
    assert_equal %w[gone.png wide.png doc ../../secret.png].map { "trunk/index.html shows #{it}, which leads nowhere" }, check.broken
  end

  def test_finds_a_link_to_a_heading_that_isn_t_there = write("trunk/index.html" => %(<a href="doc/guide.html#instal">Install</a>), "trunk/doc/guide.html" => %(<h2 id="install">Install</h2>)) do
    assert_equal ["trunk/index.html links to doc/guide.html#instal, which leads nowhere"], check.broken
  end

  def test_finds_a_link_to_a_heading_of_its_own_page_that_isn_t_there = write("trunk/doc/guide.html" => %(<h2 id="install">Install</h2><a href="#usage">Usage</a>)) do
    assert_equal ["trunk/doc/guide.html links to #usage, which leads nowhere"], check.broken
  end

  def test_finds_a_link_out_of_the_site = write("index.html" => %(<a href="../secret.txt">Secret</a> <a href="..">Up</a>)) do
    File.write(File.join(File.dirname(@site), "secret.txt"), "") unless File.exist?(File.join(File.dirname(@site), "secret.txt"))

    assert_equal ["index.html links to ../secret.txt, which leads nowhere", "index.html links to .., which leads nowhere"], check.broken
  end

  def test_finds_a_link_to_a_folder_without_an_index = write("index.html" => %(<a href="trunk/">Trunk</a>), "trunk/notes.txt" => "") do
    assert_equal ["index.html links to trunk/, which leads nowhere"], check.broken
  end

  def test_passes_a_site_without_a_broken_link = write("index.html" => %(<a href="#">Top</a>)) { assert_nil check.run }

  def test_stops_on_a_broken_link_with_each_page_and_link = write("index.html" => %(<a href="a.html">A</a>), "b.html" => %(<a href="c.html#d">C</a>)) do
    error = assert_raises(RDoculous::Error) { check.run }

    assert_equal "b.html links to c.html#d, which leads nowhere\nindex.html links to a.html, which leads nowhere", error.message
  end

  def test_keeps_the_links_of_a_page_in_the_order_the_build_noted_them = write("index.html" => %(<a href="z.html">Z</a><a href="a.html">A</a>)) do
    assert_equal ["index.html links to z.html, which leads nowhere", "index.html links to a.html, which leads nowhere"], check.broken
  end

  def test_finds_a_link_to_a_heading_on_a_page_of_another_run = write("v1/index.html" => %(<a href="../v2/guide.html#start">Guide</a>), "v2/guide.html" => "") do
    assert_equal ["v1/index.html links to ../v2/guide.html#start, which leads nowhere"], check.broken

    @notes.of("v2/guide.html").anchor("start")

    assert_empty check.broken
  end

  def test_reads_the_links_of_every_run = write("a.html" => %(<a href="missing.html">M</a>), "b.html" => "") do
    other = RDoculous::PageNotes.new.tap { it.of("b.html").html(%(<a href="gone.html">G</a>)) }

    assert_equal ["a.html links to missing.html, which leads nowhere", "b.html links to gone.html, which leads nowhere"], RDoculous::LinkCheck.of(@site, [@notes, other]).broken
  end

  private def check = RDoculous::LinkCheck.of(@site, [@notes])

  private def write(files)
    @notes = RDoculous::PageNotes.new
    files.each do |path, text|
      file = File.join(@site, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, text)
      @notes.of(path).html(text) if path.end_with?(".html")
    end
    yield if block_given?
  end
end
