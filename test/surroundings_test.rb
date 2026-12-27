# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SurroundingsTest < Minitest::Test
  def test_gives_a_path_in_the_project_from_its_root = assert_equal %w[docs/guide.md docs/], %w[gems/cart/docs/guide.md gems/cart/docs/].map { cart.from_project(it) }

  def test_gives_a_path_outside_the_project_by_the_folders_above_its_root = assert_equal %w[../../docs/ ../../gems/tea/a.md ../../gems/cart ../../gems/cartons/a.md], %w[docs/ gems/tea/a.md gems/cart gems/cartons/a.md].map { cart.from_project(it) }

  def test_leaves_a_path_as_it_is_for_a_project_that_is_a_whole_repository = assert_equal "docs/guide.md", RDoculous::Surroundings::NONE.from_project("docs/guide.md")

  private def cart = RDoculous::Surroundings.new(prefix: "gems/cart/")
end
