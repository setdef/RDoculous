# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class RDocOptionsTest < Minitest::Test
  def test_has_rdoc_s_defaults_without_the_file = assert_equal "rdoc", loaded("").markup

  def test_has_the_options_of_the_file_in_place_of_rdoc_s_defaults = assert_equal ["markdown", :private, false], loaded("markup: markdown\nvisibility: :private\n").then { [it.markup, it.visibility, it.show_hash] }

  def test_reads_the_file_that_rdoc_wrote_before_its_sixth_version = assert_equal ["Tea", "tomdoc"], loaded("--- !ruby/object:RDoc::Options\nencoding: UTF-8\nstatic_path: []\nrdoc_include: []\nmarkup: tomdoc\ntitle: Tea\n").then { [it.title, it.markup] }

  def test_reads_the_file_of_a_folder = Dir.mktmpdir do |folder|
    File.write(File.join(folder, ".rdoc_options"), "title: Tea\n")

    assert_equal "Tea", RDoculous::RDocOptions.in(folder).loaded.title
  end

  def test_has_rdoc_s_defaults_in_a_folder_without_the_file = Dir.mktmpdir { assert_nil RDoculous::RDocOptions.in(it).loaded.title }

  def test_gives_each_run_options_of_its_own
    options = RDoculous::RDocOptions.new("autolink_excluded_words:\n- Tea\n")
    options.loaded.autolink_excluded_words << "Cup"

    assert_equal %w[Tea], options.loaded.autolink_excluded_words
  end

  def test_stops_at_a_file_that_isn_t_rdoc_s_options = assert_equal "RDoc can't read .rdoc_options: .rdoc_options is not a valid rdoc options file", refusal("- markup\n")

  def test_stops_at_an_encoding_that_ruby_lacks = assert_equal "RDoc can't read .rdoc_options: unknown encoding name - tea", refusal("encoding: tea\n")

  def test_stops_at_a_pattern_that_ruby_can_t_read = assert_match(/\ARDoc can't read \.rdoc_options: end pattern with unmatched parenthesis: /, refusal("exclude:\n- (\n"))

  def test_leaves_out_the_theme_and_the_encoding_that_a_site_can_t_have = assert_equal(
    [
      "leaving out generator_name: darkfish in .rdoc_options, since RDoculous has themes of its own",
      "leaving out encoding: ISO-8859-1 in .rdoc_options, since a site's pages are in UTF-8",
    ],
    left_out("generator_name: darkfish\nencoding: ISO-8859-1\n")
  )

  def test_leaves_nothing_out_of_the_options_that_a_site_has = ["", "generator_name: aliki\nencoding: utf-8\n", "encoding:\n", "--- !ruby/object:RDoc::Options\nstatic_path: []\nrdoc_include: []\n"].each { assert_empty left_out(it), it }

  def test_stays_in_the_current_folder = assert_equal(Dir.pwd, loaded("title: Tea\n").then { Dir.pwd })

  private def loaded(text) = RDoculous::RDocOptions.new(text).loaded

  private def left_out(text) = RDoculous::RDocOptions.new(text).left_out

  private def refusal(text) = assert_raises(RDoculous::Error) { loaded(text) }.message
end
