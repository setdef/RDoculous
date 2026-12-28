# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/counting_git"
require_relative "../support/rdoc_choice"
require_relative "../support/shop"

class ReleaseTest < Minitest::Test
  def test_sits_in_the_folder_it_s_given = assert_equal RDoculous::SiteFolder.new(["latest"]), release_at(RDoculous::Git.new(Shop.repository.root), RDoculous::Release::Tag.new("v1.1.0", "1.1.0"), folder: RDoculous::SiteFolder.new(["latest"])).folder

  def test_is_labeled_with_its_tag = assert_equal "v1.10.3", release("v1.10.3").label

  def test_is_released_as_a_prerelease_too = assert_equal [true, true], %w[v1.0.0 v1.0.0-beta.1].map { release(it).released? }

  def test_gives_its_version_as_semver_and_rubygems_write_it = assert_equal %w[1.0.0-beta.1 1.0.0.pre.beta.1], [release("v1.0.0-beta.1").semver, release("v1.0.0-beta.1").gem_version]

  def test_reads_the_plain_files_the_docs_are_built_from_as_the_tag_has_them = assert_equal(
    {
      "README.md" => "# Shop\n\nRelease 1.1.0.\n\nRead [the guide](doc/guide.md).\n",
      "doc/guide.md" => "# Guide\n\nBack to [the README](../README.md#shop).\n\n![cart](images/cart.png)\n",
      "doc/images/cart.png" => "PNG\x00 of the cart.\n",
      "doc/images/unused.png" => "PNG\x00 that no page shows.\n",
      "doc/old.md" => "# Old\n",
      "examples/README.md" => "# Examples\n\n[![The cart](../doc/images/cart.png)](cart/app.rb)\n",
      "examples/cart/app.rb" => "# Prints the cart.\nputs Shop.cart\n",
      "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
      "sig/examples/cart/app.rbs" => "# The cart example.\nclass CartApp\nend\n",
    },
    RDocChoice.files(release("v1.1.0"))
  )

  def test_reads_the_file_the_main_page_names_with_the_files_the_docs_are_built_from = assert_equal "# A test.\n", RDocChoice.files(release("v1.1.0", main_page: "test/shop_test.rb")).fetch("test/shop_test.rb")

  def test_reads_no_file_the_docs_aren_t_built_from_without_a_main_page = refute_includes RDocChoice.files(release("v1.1.0")), "test/shop_test.rb"

  def test_gives_the_release_the_main_page = assert_equal RDoculous::MainPage.new(names: ["profile/README.md"]), release("v1.1.0", main_page: "profile/README.md").main_page

  def test_reads_any_plain_file_the_tag_has_among_the_paths_asked = assert_equal(
    { "doc/images/cart.png" => "PNG\x00 of the cart.\n", "doc/old.md" => "# Old\n" },
    release("v1.1.0").read(%w[doc/images/cart.png doc/old.md doc/link.md doc/new.md])
  )

  def test_lists_the_tag_once_for_the_files_and_the_copies_of_a_build
    git = CountingGit.new(Shop.repository.root)
    release = release_at(git, RDoculous::Release::Tag.new("v1.1.0", "1.1.0"))
    RDocChoice.files(release)
    release.given(%w[doc/images/cart.png])

    assert_equal 1, git.tree_listings
  end

  private def release(tag, main_page: nil) = release_at(RDoculous::Git.new(Shop.repository.root), RDoculous::Release::Tag.new(tag, tag.delete_prefix("v")), sources: RDoculous::Sources.new(main_page: RDoculous::MainPage.new(names: [main_page].compact)))

  private def release_at(git, tag, folder: RDoculous::SiteFolder.new(["v1.1"]), **) = RDoculous::Release.new(revision: RDoculous::GitCheckout.new(root: Shop.repository.root, git:).tagged(tag), tag:, folder:, **)
end
