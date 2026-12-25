# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/shop"

class CheckoutTest < Minitest::Test
  def test_reads_a_repository_from_git_at_its_root = assert_equal [RDoculous::GitCheckout, Shop.repository.root], RDoculous::Checkout.at(File.join(Shop.repository.root, "doc"), output: nil).then { [it.class, it.root] }

  def test_says_nothing_of_where_it_reads_a_repository = assert_empty announced(RDoculous::Checkout.at(Shop.repository.root, output: nil))

  def test_reads_a_folder_that_no_repository_holds_from_the_folder = Dir.mktmpdir do |folder|
    assert_equal "rdoculous: reading the files in #{RDoculous::RealFolder.of(folder).path}, since no git repository holds it\n", announced(RDoculous::Checkout.at(folder, output: nil))
  end

  def test_leaves_the_output_folder_out_of_a_folder_that_no_repository_holds = Dir.mktmpdir do |folder|
    FileUtils.mkdir_p(File.join(folder, "public"))
    File.write(File.join(folder, "public/index.md"), "# Site\n")

    assert_empty RDoculous::Checkout.at(folder, output: File.join(folder, "public")).head.listed
  end

  private def announced(checkout) = StringIO.new.tap { checkout.announce(it) }.string
end
