# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LeftOutFilesTest < Minitest::Test
  def setup
    @store = RDoc::Store.new(RDoc::Options.new)
    @store.add_file("README.md")
    @store.add_file("sig/event.rbs")
  end

  def test_removes_the_file_from_the_store
    @store.leave_out("sig/event.rbs", RuntimeError.new("Syntax error"))

    assert_equal ["README.md"], @store.all_files.map(&:relative_name)
  end

  def test_notes_the_first_line_of_why = assert_equal({ "sig/event.rbs" => "Syntax error" }, @store.tap { it.leave_out("sig/event.rbs", RuntimeError.new("Syntax error\nat 3:4")) }.left_out_files)

  def test_notes_no_file_before_one_is_left_out = assert_empty @store.left_out_files
end
