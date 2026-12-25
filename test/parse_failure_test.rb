# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class ParseFailureTest < Minitest::Test
  def test_gives_the_first_line_of_the_message = assert_equal "Syntax error", RDoculous::ParseFailure.new(RuntimeError.new("Syntax error\nat 3:4")).reason

  def test_leaves_the_name_rbs_gave_its_buffer_off_the_start = assert_equal "3:0...3:3: Syntax error", RDoculous::ParseFailure.new(RuntimeError.new("a.rbs:3:0...3:3: Syntax error")).reason

  def test_keeps_a_buffer_name_that_is_not_at_the_start = assert_equal "in a.rbs: Syntax error", RDoculous::ParseFailure.new(RuntimeError.new("in a.rbs: Syntax error")).reason

  def test_gives_nothing_when_the_message_is_empty = assert_equal "", RDoculous::ParseFailure.new(RuntimeError.new("")).reason
end
