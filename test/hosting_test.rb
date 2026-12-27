# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class HostingTest < Minitest::Test
  Lines = Data.define(:path, :ends)

  def test_escapes_a_path_and_a_tag_but_their_slashes = assert_equal "https://github.com/setdef/shop/blob/v1.0%2B1/doc/50%25%20off%3F%20%23%C3%A9.md", hosting("v1.0+1").file("doc/50% off? #é.md")

  def test_leads_to_a_file_or_a_folder_outside_the_project = assert_equal(
    %w[https://github.com/setdef/shop/blob/v1.0/LICENSE https://github.com/setdef/shop/blob/v1.0/gems/tea https://github.com/setdef/shop/blob/v1.0],
    %w[../../LICENSE ../tea ../..].map { hosting(prefix: "gems/cart/").file(it) }
  )

  def test_leads_to_the_first_and_the_last_line = assert_equal "https://github.com/setdef/shop/blob/v1.0/lib/shop.rb#L3-L5", hosting.lines(Lines.new("lib/shop.rb", [3, 5]))

  def test_leads_to_the_only_line = assert_equal "https://github.com/setdef/shop/blob/v1.0/lib/shop.rb#L3", hosting.lines(Lines.new("lib/shop.rb", [3]))

  def test_leads_nowhere_without_a_host = assert_equal [nil, nil], RDoculous::NoHosting::NONE.then { [it.file("README.md"), it.lines(Lines.new("lib/shop.rb", [3]))] }

  def test_leads_to_a_file_of_a_project_in_a_folder_of_the_repository = assert_equal "https://github.com/setdef/shop/blob/v1.0/gems/tea%20cart/lib/cart.rb#L3", hosting(prefix: "gems/tea cart/").lines(Lines.new("lib/cart.rb", [3]))

  private def hosting(ref = "v1.0", prefix: "") = RDoculous::Hosting.new(root: "https://github.com/setdef/shop/blob", ref:, prefix:)
end
