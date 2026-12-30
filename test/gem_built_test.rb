# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "test_helper"

class GemBuiltTest < Minitest::Test
  Job = Data.define(:name)

  def test_ends_with_the_counts_under_the_gem_s_name = assert_equal "\ncart\nFiles: 1\n", ended_with("\nFiles: 1\n")

  # RDoc counts what trunk has, and a site can be without trunk's docs.
  def test_ends_with_nothing_without_counts = assert_empty ended_with("")

  private def ended_with(counts)
    out = StringIO.new
    console = RDoculous::Console.new(out:, err: StringIO.new)
    RDoculous::GemSet::Built.new(job: Job.new("cart"), counts:).count(console)
    console.finish
    out.string
  end
end
