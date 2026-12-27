# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class RemoteTest < Minitest::Test
  SHOP = "https://github.com/setdef/shop/blob/v1.0/README.md"

  def test_knows_a_repository_by_every_form_of_its_address = %w[
    https://github.com/setdef/shop.git
    https://github.com/setdef/shop
    https://github.com/setdef/shop/
    http://github.com/setdef/shop.git/
    https://github.com:443/setdef/shop.git
    git://github.com/setdef/shop.git
    ssh://git@github.com/setdef/shop.git
    ssh://git@github.com:22/setdef/shop.git
    git@github.com:setdef/shop.git
    git@github.com:/setdef/shop.git
    github.com:setdef/shop
  ].each { assert_equal SHOP, readme(it), it }

  def test_never_gives_the_user_name_or_the_password = %w[https://token@github.com/setdef/shop.git https://user:secret@github.com/setdef/shop.git].each { assert_equal SHOP, readme(it), it }

  def test_keeps_a_dot_in_a_repository_s_name = assert_equal "https://github.com/setdef/shop.rb/blob/v1.0/README.md", readme("https://github.com/setdef/shop.rb.git")

  def test_takes_a_number_for_an_owner_s_name = assert_equal "https://github.com/22/shop/blob/v1.0/README.md", readme("git@github.com:22/shop.git")

  def test_knows_where_each_host_has_a_repository_s_files = assert_equal(
    %w[https://gitlab.com/setdef/tools/shop/-/blob/v1.0/README.md https://codeberg.org/setdef/shop/src/v1.0/README.md],
    %w[git@gitlab.com:setdef/tools/shop.git https://codeberg.org/setdef/shop.git].map { readme(it) }
  )

  def test_knows_no_address_of_any_other_repository = ["", "origin", ".", "../shop", "/srv/git/shop.git", "C:/git/shop.git", "/srv/github.com:setdef/shop.git", "file:///srv/git/shop.git", "git@example.com:setdef/shop.git", "https://example.com/github.com/shop.git", "https://github.com.example.com/setdef/shop.git", "https://github.com/shop", "https://github.com/setdef/shop?a=b"].each { assert_nil readme(it), it }

  private def readme(address) = RDoculous::Remote.at(address)&.hosting("v1.0", "")&.file("README.md")
end
