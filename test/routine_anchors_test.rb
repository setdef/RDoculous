# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class RoutineAnchorsTest < Minitest::Test
  Routine = Struct.new(:aref, :html_name, :token_stream)

  def test_lists_the_id_of_a_method_and_of_its_source_when_the_page_shows_it = assert_equal %w[method-i-add add-source], ids(Routine.new("method-i-add", "add", [:token]))

  def test_lists_only_the_id_of_a_method_with_no_source = assert_equal %w[method-i-add], ids(Routine.new("method-i-add", "add", nil))

  def test_lists_the_ids_of_each_method_of_a_group_in_order = assert_equal %w[a a-source b], RDoculous::RoutineAnchors.all([Routine.new("a", "a", [1]), Routine.new("b", "b", nil)])

  private def ids(routine) = RDoculous::RoutineAnchors.new(routine).to_a
end
