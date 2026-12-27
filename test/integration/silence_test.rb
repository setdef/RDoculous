# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class SilenceTest < Minitest::Test
  def test_drops_what_the_block_prints_and_returns_what_it_returns = assert_output("before\nafter\n", "") do
    puts "before"
    assert_equal(1, RDoculous::Silence.during { [$stdout, $stderr].each { it.write("lost") } && 1 })
    puts "after"
  end

  def test_drops_nothing_after_a_block_that_fails = assert_output("after\n", "") do
    assert_raises(Interrupt) { RDoculous::Silence.during { raise Interrupt } }
    puts "after"
  end
end
