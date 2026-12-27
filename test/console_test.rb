# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "test_helper"

class ConsoleTest < Minitest::Test
  def test_says_what_a_build_does_on_standard_error_after_the_command_s_name = assert_equal(["", "rdoculous: building trunk\n"], printed { it.say("building trunk") })

  def test_shows_what_a_build_finds_out_on_standard_output_as_it_is = assert_equal(["Files: 3\n", ""], printed { it.show("Files: 3\n") })

  private def printed
    streams = [StringIO.new, StringIO.new]
    yield RDoculous::Console.new(out: streams.first, err: streams.last)
    streams.map(&:string)
  end
end
