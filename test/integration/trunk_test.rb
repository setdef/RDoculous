# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/counting_git"
require_relative "../support/rdoc_choice"
require_relative "../support/shop"

class TrunkTest < Minitest::Test
  def test_has_no_version_as_semver_or_rubygems_writes_one = assert_equal [nil, nil], [trunk.semver, trunk.gem_version]

  def test_reads_the_files_the_docs_are_built_from_as_the_commit_head_names_has_them = assert_equal(
    {
      "README.md" => "# Shop\n\nRelease 1.3.0, a preview.\n",
      "doc/guide.md" => "# Guide\n\nBack to [the README](../README.md#shop).\n\n![cart](images/cart.png)\n",
      "doc/images/cart.png" => "PNG\x00 of the cart.\n",
      "doc/images/unused.png" => "PNG\x00 that no page shows.\n",
      "doc/old.md" => "# Old\n",
      "examples/README.md" => "# Examples\n\n[![The cart](../doc/images/cart.png)](cart/app.rb)\n",
      "examples/cart/app.rb" => "# Prints the cart.\nputs Shop.cart\n",
      "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
      "sig/examples/cart/app.rbs" => "# The cart example.\nclass CartApp\nend\n",
    },
    RDocChoice.files(trunk)
  )

  def test_reads_the_file_the_main_page_names_with_the_files_the_docs_are_built_from = assert_equal "# A test.\n", RDocChoice.files(trunk(main_page: "test/shop_test.rb")).fetch("test/shop_test.rb")

  def test_reads_no_file_the_docs_aren_t_built_from_without_a_main_page = refute_includes RDocChoice.files(trunk), "test/shop_test.rb"

  def test_reads_no_file_git_doesn_t_track = assert_empty RDocChoice.files(trunk).keys & %w[doc/new.md doc/ignored.md]

  def test_reads_no_change_the_checkout_holds_uncommitted = refute_includes RDocChoice.files(trunk).fetch("README.md"), "uncommitted"

  def test_reads_a_file_the_checkout_lacks_as_the_commit_has_it = assert_equal "# Old\n", RDocChoice.files(trunk).fetch("doc/old.md")

  def test_reads_any_plain_file_of_the_commit_among_the_paths_asked = assert_equal(
    { "doc/images/cart.png" => "PNG\x00 of the cart.\n", "README.md" => "# Shop\n\nRelease 1.3.0, a preview.\n", "doc/old.md" => "# Old\n" },
    trunk.read(%w[doc/images/cart.png README.md doc/link.md doc/new.md doc/ignored.md doc/old.md doc/missing.png])
  )

  def test_gives_no_file_that_a_pattern_of_the_settings_covers = assert_equal({ "README.md" => "# Shop\n\nRelease 1.3.0, a preview.\n" }, trunk(excluded: %w[doc/images]).given(%w[doc/images/cart.png README.md]))

  def test_builds_no_page_of_a_file_that_a_pattern_of_the_settings_covers = assert_equal %w[README.md doc/old.md lib/shop.rb], RDocChoice.files(trunk(excluded: %w[doc/guide.md doc/images examples sig/examples])).keys.sort

  def test_is_in_the_trunk_folder = assert_equal RDoculous::SiteFolder.new(["trunk"]), trunk.folder

  def test_is_no_release = assert_same false, trunk.released?

  def test_is_labeled_trunk = assert_equal "trunk", trunk.label

  def test_lists_the_commit_once_for_the_files_and_the_copies_of_a_build
    git = CountingGit.new(Shop.repository.root)
    trunk = RDoculous::Trunk.new(revision: RDoculous::GitCheckout.new(root: Shop.repository.root, git:).head)
    RDocChoice.files(trunk)
    trunk.given(%w[doc/images/cart.png])

    assert_equal 1, git.tree_listings
  end

  private def trunk(main_page: nil, excluded: [])
    root = Shop.repository.root
    sources = RDoculous::Sources.new(main_page: RDoculous::MainPage.new(names: [main_page].compact), excluded: excluded.map { RDoculous::PathPattern.new(text: it) })
    RDoculous::Trunk.new(revision: RDoculous::GitCheckout.new(root:).head, sources:)
  end
end
