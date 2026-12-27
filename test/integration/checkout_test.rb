# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/shop"

class CheckoutTest < Minitest::Test
  def test_reads_a_repository_from_git_at_its_root = assert_equal [RDoculous::GitCheckout, Shop.repository.root], RDoculous::Checkout.at(File.join(Shop.repository.root, "doc"), output: "doc").then { [it.class, it.root] }

  def test_takes_the_nearest_folder_with_a_settings_file_as_the_root
    repository = Repository.new.write({ "gems/cart/lib/cart.rb" => "", "gems/tea/README.md" => "# Tea\n" }.merge(settings("", "gems/cart", "gems/cart/lib/old")))

    assert_equal({ "gems/cart" => "gems/cart", "gems/cart/lib" => "gems/cart", "gems/tea" => "", "." => "" }, roots(repository, "gems/cart", "gems/cart/lib", "gems/tea", "."))
  ensure
    repository&.delete
  end

  def test_takes_the_repository_s_root_when_no_folder_up_to_it_has_a_settings_file
    repository = Repository.new.write({ "gems/cart/README.md" => "# Cart\n", "gems/tea/#{RDoculous::SettingsFile::PATH}/README.md" => "# A folder\n" })

    assert_equal({ "gems/cart" => "", "gems/tea" => "", "." => "" }, roots(repository, "gems/cart", "gems/tea", "."))
  ensure
    repository&.delete
  end

  def test_looks_for_no_settings_file_above_the_repository = Dir.mktmpdir do |folder|
    path = File.join(folder, RDoculous::SettingsFile::PATH)
    FileUtils.mkdir_p([File.dirname(path), File.join(folder, "shop")])
    File.write(path, "")
    system("git", "init", "--quiet", File.join(folder, "shop"), exception: true)

    assert_equal RDoculous::RealFolder.of(File.join(folder, "shop")).path, RDoculous::Checkout.at(File.join(folder, "shop"), output: "doc").root
  end

  def test_says_nothing_of_where_it_reads_a_repository = assert_empty announced(RDoculous::Checkout.at(Shop.repository.root, output: "doc"))

  def test_reads_a_folder_that_no_repository_holds_from_the_folder = Dir.mktmpdir do |folder|
    assert_equal "rdoculous: reading the files in #{RDoculous::RealFolder.of(folder).path}, since no git repository holds it\n", announced(RDoculous::Checkout.at(folder, output: "doc"))
  end

  def test_leaves_the_output_folder_out_of_a_folder_that_no_repository_holds = Dir.mktmpdir do |folder|
    FileUtils.mkdir_p(File.join(folder, "public"))
    File.write(File.join(folder, "public/index.md"), "# Site\n")

    assert_empty RDoculous::Checkout.at(folder, output: File.join(folder, "public")).head.listed
  end

  private def settings(*folders) = folders.to_h { [File.join(*it, RDoculous::SettingsFile::PATH).delete_prefix("/"), ""] }

  # Each root by the folder that it's found from, both from the repository's root.
  private def roots(repository, *folders) = folders.to_h { [it, RDoculous::Checkout.at(File.join(repository.root, it), output: "doc").root.delete_prefix(repository.root).delete_prefix("/")] }

  private def announced(checkout) = StringIO.new.tap { checkout.announce(RDoculous::Console.new(out: StringIO.new, err: it)) }.string
end
