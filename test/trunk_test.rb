# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/shop"

class TrunkTest < Minitest::Test
  def test_reads_the_files_the_docs_are_built_from_as_the_checkout_has_them = assert_equal(
    {
      "README.md" => "# Shop\n\nOn trunk, with an uncommitted change.\n",
      "doc/guide.md" => "# Guide\n\nBack to [the README](../README.md#shop).\n\n![cart](images/cart.png)\n",
      "doc/new.md" => "# New\n",
      "examples/README.md" => "# Examples\n\n[![The cart](../doc/images/cart.png)](cart/app.rb)\n",
      "examples/cart/app.rb" => "# Prints the cart.\nputs Shop.cart\n",
      "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    },
    trunk.files
  )

  def test_reads_the_file_the_main_page_names_with_the_files_the_docs_are_built_from = assert_equal "# A test.\n", trunk(main_page: "test/shop_test.rb").files.fetch("test/shop_test.rb")

  def test_reads_no_file_the_docs_aren_t_built_from_without_a_main_page = refute_includes trunk.files, "test/shop_test.rb"

  def test_reads_any_plain_file_git_lists_among_the_paths_asked = assert_equal(
    { "doc/images/cart.png" => "A picture of the cart.\n", "README.md" => "# Shop\n\nOn trunk, with an uncommitted change.\n" },
    trunk.read(%w[doc/images/cart.png README.md doc/link.md doc/ignored.md doc/old.md doc/missing.png])
  )

  def test_is_in_the_trunk_folder = assert_equal "trunk", trunk.folder

  def test_is_labeled_trunk = assert_equal "trunk", trunk.label

  private def trunk(main_page: nil)
    root = Shop.repository.root
    RDoculous::Trunk.new(git: RDoculous::Git.new(root), root:, sources: RDoculous::Sources.new(main_page: RDoculous::MainPage.new(named: main_page)))
  end
end
