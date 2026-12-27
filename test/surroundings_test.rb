# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SurroundingsTest < Minitest::Test
  Files = Data.define do
    def file(path) = ("https://example.com/#{path}" unless path.end_with?("gone.md"))
  end

  def test_gives_a_path_in_the_project_from_its_root = assert_equal %w[docs/guide.md docs/], %w[gems/cart/docs/guide.md gems/cart/docs/].map { cart.from_project(it) }

  def test_gives_a_path_outside_the_project_by_the_folders_above_its_root = assert_equal %w[../../docs/ ../../gems/tea/a.md ../../gems/cart ../../gems/cartons/a.md], %w[docs/ gems/tea/a.md gems/cart gems/cartons/a.md].map { cart.from_project(it) }

  def test_leaves_a_path_as_it_is_for_a_project_that_is_a_whole_repository = assert_equal "docs/guide.md", RDoculous::Surroundings::NONE.from_project("docs/guide.md")

  def test_has_the_address_of_a_path_that_stays_in_the_repository = assert_equal %w[https://example.com/../../LICENSE?plain=1#a https://example.com/../tea https://example.com/../..], %w[../../../LICENSE?plain=1#a ../../tea/ ../../..].map { led(it) }

  def test_has_no_address_of_a_path_that_leaves_the_repository = assert_equal [nil, nil, nil], [led("../../../../a.md"), led("../../../.."), led("../../a.md", RDoculous::Surroundings::NONE.with(files: Files.new))]

  def test_has_no_address_of_a_file_of_the_project_or_of_another_site = %w[guide.md ../LICENSE #top https://example.com/../../../a.md /../../a.md].each { assert_nil led(it), it }

  def test_has_no_address_of_what_the_commit_lacks = assert_nil led("../../gone.md")

  private def led(url, surroundings = cart) = surroundings.destination(RDoculous::FileLink.new(url:, page: "docs/guide_md.html"))

  private def cart = RDoculous::Surroundings.new(root: RDoculous::RootPath.new("gems/cart/"), files: Files.new)
end
