# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "test_helper"

class ReportTest < Minitest::Test
  Version = Data.define(:label, :released?)

  RDOC = Data.define(:stats).new(Data.define(:summary).new("Files:      2\n"))

  Added = Data.define(:left_out)

  def test_gives_the_version_before_each_thing_it_leaves_out = assert_equal(["", "rdoculous: v1.0.0: leaving out a.rb\nrdoculous: v1.0.0: leaving out b.rb\n"], printed(true) { it.left_out(Added.new(["leaving out a.rb", "leaving out b.rb"])) })

  def test_ends_the_build_with_the_counts_of_a_version_that_isn_t_released_after_a_blank_line_as_rdoc_does = assert_equal(["\nFiles:      2\n", ""], printed(false) { it.counts(RDOC) })

  def test_doesn_t_end_the_build_with_the_counts_of_a_release = assert_equal(["", ""], printed(true) { it.counts(RDOC) })

  private def printed(released)
    streams = [StringIO.new, StringIO.new]
    console = RDoculous::Console.new(out: streams.first, err: streams.last)
    yield RDoculous::Report.new(version: Version.new("v1.0.0", released), console:)
    console.finish
    streams.map(&:string)
  end
end
