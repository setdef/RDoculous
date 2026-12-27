# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "test_helper"

class ConsoleTest < Minitest::Test
  def test_says_what_a_build_does_on_standard_error_after_the_command_s_name = assert_equal "rdoculous: building trunk\n", StringIO.new.tap { RDoculous::Console.new(err: it).say("building trunk") }.string
end
