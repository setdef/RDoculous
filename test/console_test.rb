# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "test_helper"

class ConsoleTest < Minitest::Test
  def test_says_what_a_build_does_on_standard_error_after_the_command_s_name = assert_equal(["", "rdoculous: building trunk\n"], printed { it.say("building trunk") })

  def test_keeps_what_a_build_ends_with_until_the_end = assert_equal(["", ""], printed { it.end_with("Files: 3\n") })

  def test_prints_it_on_standard_output_as_it_is = assert_equal(["Files: 3\n", ""], printed { |console| console.tap { it.end_with("Files: 3\n") }.finish })

  def test_ends_with_nothing_by_itself = assert_equal(["", ""], printed(&:finish))

  private def printed
    streams = [StringIO.new, StringIO.new]
    yield RDoculous::Console.new(out: streams.first, err: streams.last)
    streams.map(&:string)
  end
end
