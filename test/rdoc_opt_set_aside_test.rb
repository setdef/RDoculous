# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class RDocOptSetAsideTest < Minitest::Test
  HTML = "since a site's pages are in HTML"
  THEMES = "since RDoculous has themes of its own"
  WRITES = "since a build writes a site"
  OTHER_OUTPUTS = { "--pipe" => "-p", "--dry-run" => "--dry-run", "--coverage-report" => "-C", "--server" => "--server=4001", "--write-options" => "--write-options" }.freeze

  def test_names_the_option_that_asks_for_docs_for_ri
    assert_left_out "--ri in RDOCOPT, #{HTML}", "-r"
    assert_left_out "--ri-site in RDOCOPT, #{HTML}", "--ri-site"
    assert_left_out "--format ri in RDOCOPT, #{HTML}", "--format=ri"
  end

  def test_leaves_out_another_theme = assert_left_out("--format darkfish in RDOCOPT, #{THEMES}", "-fdarkfish")

  def test_leaves_out_another_encoding = assert_left_out("--encoding ISO-8859-1 in RDOCOPT, since a site's pages are in UTF-8", "-eISO-8859-1")

  def test_leaves_out_what_has_rdoc_do_something_other_than_write_a_site = OTHER_OUTPUTS.each { |name, option| assert_left_out("#{name} in RDOCOPT, #{WRITES}", option) }

  def test_leaves_nothing_out_of_the_options_that_a_site_follows = assert_empty(left_out(%w[--format aliki --encoding utf-8 --op elsewhere --template darkfish --no-dry-run --no-coverage-report --quiet]))

  private def assert_left_out(note, option) = assert_equal(["leaving out #{note}"], left_out([option]), option)

  private def left_out(arguments) = RDoculous::RDocOpt::SetAside.of(RDoc::Options.new.parse(arguments))
end
