# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class GemNamesTest < Minitest::Test
  def test_has_nothing_against_gems_with_a_name_each = assert_empty clashes("gems/cart", "plugins/cart-api")

  def test_finds_gems_whose_folders_have_one_name_whatever_its_case = assert_equal ["gems/cart and plugins/Cart have one name, and the sites of a set are in folders of their gems' names"], clashes("gems/api", "gems/cart", "plugins/Cart")

  def test_finds_a_gem_with_the_name_of_what_is_beside_the_sites = assert_equal(
    ["index.html", "index.md", "llms.txt", "created.rid", "rdoculous-#{RDoculous::VERSION}"].map { "gems/#{it} has the name of #{it}, which RDoculous puts beside the sites" },
    ["index.html", "index.md", "llms.txt", "created.rid", "rdoculous-#{RDoculous::VERSION}"].flat_map { clashes("gems/#{it}") }
  )

  def test_finds_a_set_without_gems = assert_equal ["gems covers no folder that is a gem, so there is nothing to build"], clashes

  Set = Data.define(:gems) do
    def folders = self
    def file = self
    def block = self
    def setting = RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(%(gems "*"\n)).nodes.fetch(0))
    def lines(faults) = faults.map(&:message)
  end

  private def clashes(*gems) = RDoculous::GemSet::Names.new(set: Set.new(gems)).complaints
end
