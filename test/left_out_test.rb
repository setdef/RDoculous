# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LeftOutTest < Minitest::Test
  def setup
    @store = RDoc::Store.new(RDoc::Options.new)
    @store.add_file("README.md")
    @store.add_file("sig/event.rbs")
  end

  def test_removes_the_file_from_the_store
    @store.leave_out("sig/event.rbs", RuntimeError.new("Syntax error"))

    assert_equal ["README.md"], @store.all_files.map(&:relative_name)
  end

  def test_says_why_it_left_a_file_out_in_one_line = assert_equal(Set["leaving out sig/event.rbs, which RDoc can't parse: Syntax error"], @store.tap { it.leave_out("sig/event.rbs", RuntimeError.new("Syntax error\nat 3:4")) }.left_out)

  def test_leaves_out_nothing_at_first = assert_empty @store.left_out
end
