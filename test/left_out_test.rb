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

  def test_says_once_what_it_doesn_t_do_with_a_page_s_html_that_a_browser_could_read_in_more_than_one_way = assert_equal(
    Set["leaving the raw HTML on Cart.html out of the link check, the files to copy, and the page's Markdown file, since a browser could read it in more than one way: Two ways"],
    @store.tap { |store| 2.times { store.leave_html_unread("Cart.html", "Two ways") } }.left_out
  )

  def test_leaves_out_nothing_at_first = assert_empty @store.left_out
end
