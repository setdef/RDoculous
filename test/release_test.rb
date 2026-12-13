# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/repository"
require_relative "support/counting_git"
require_relative "support/shop"

class ReleaseTest < Minitest::Test
  def test_takes_the_newest_patch_of_each_minor_version_newest_first = assert_equal %w[v10.1.0 v1.10.0 v1.9.10 v0.1.0], labels(%w[v0.1.0 v1.9.2 v1.10.0 v10.1.0 v1.9.10 v1.9.3])

  def test_leaves_out_tags_that_name_no_release = assert_equal %w[v2.0.0], labels(%w[v2.0.0 v2.1.0-rc.1 v2.2 2.3.0 nightly v2.4.0.pre v2.5.0.1 release-v2.6.0])

  def test_names_its_folder_for_its_minor_version = assert_equal "v1.10", release("v1.10.3").folder

  def test_is_labeled_with_its_tag = assert_equal "v1.10.3", release("v1.10.3").label

  def test_gives_its_version_as_semver_writes_it = assert_equal "1.10.3", release("v1.10.3").semver

  def test_gives_a_prerelease_and_build_as_semver_writes_them = assert_equal %w[1.0.0-beta.1 1.0.0-0a.x-y 1.0.0+build.01 1.0.0-rc.1+b], %w[v1.0.0-beta.1 v1.0.0-0a.x-y v1.0.0+build.01 v1.0.0-rc.1+b].map { release(it).semver }

  def test_gives_no_semver_of_a_version_semver_rejects = assert_equal [nil] * 8, %w[v01.2.3 v1.02.3 v1.2.03 v1.0.0-01 v1.0.0- v1.0.0+ v1.0.0.rc1 v1.0].map { release(it).semver }

  def test_gives_its_version_as_rubygems_writes_it = assert_equal %w[1.2.4 1.0.0.pre.beta.1 1.0.0.rc1], %w[v1.2.4 v1.0.0-beta.1 v1.0.0.rc1].map { release(it).gem_version }

  def test_reads_the_plain_files_the_docs_are_built_from_as_the_tag_has_them = assert_equal(
    {
      "README.md" => "# Shop\n\nRelease 1.1.0.\n\nRead [the guide](doc/guide.md).\n",
      "doc/guide.md" => "# Guide\n\nBack to [the README](../README.md#shop).\n\n![cart](images/cart.png)\n",
      "doc/old.md" => "# Old\n",
      "examples/README.md" => "# Examples\n\n[![The cart](../doc/images/cart.png)](cart/app.rb)\n",
      "examples/cart/app.rb" => "# Prints the cart.\nputs Shop.cart\n",
      "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    },
    release("v1.1.0").files
  )

  def test_reads_the_file_the_main_page_names_with_the_files_the_docs_are_built_from = assert_equal "# A test.\n", release("v1.1.0", main_page: "test/shop_test.rb").files.fetch("test/shop_test.rb")

  def test_reads_no_file_the_docs_aren_t_built_from_without_a_main_page = refute_includes release("v1.1.0").files, "test/shop_test.rb"

  def test_gives_each_release_the_main_page = assert_equal [RDoculous::MainPage.new(named: "profile/README.md")], RDoculous::Release.all(RDoculous::Git.new(Shop.repository.root), sources: RDoculous::Sources.new(main_page: RDoculous::MainPage.new(named: "profile/README.md"))).map(&:main_page).uniq

  def test_reads_any_plain_file_the_tag_has_among_the_paths_asked = assert_equal(
    { "doc/images/cart.png" => "A picture of the cart.\n", "doc/old.md" => "# Old\n" },
    release("v1.1.0").read(%w[doc/images/cart.png doc/old.md doc/link.md doc/new.md])
  )

  def test_lists_the_tag_once_for_the_files_and_the_copies_of_a_build
    git = CountingGit.new(Shop.repository.root)
    release = RDoculous::Release.new(git:, tag: "v1.1.0")
    release.files
    release.copies(%w[doc/images/cart.png])

    assert_equal 1, git.tree_listings
  end

  private def labels(tags)
    repository = Repository.new.commit
    tags.each { repository.git("tag", it) }
    RDoculous::Release.all(RDoculous::Git.new(repository.root)).map(&:label)
  ensure
    repository&.delete
  end

  private def release(tag, main_page: nil) = RDoculous::Release.new(git: RDoculous::Git.new(Shop.repository.root), tag:, sources: RDoculous::Sources.new(main_page: RDoculous::MainPage.new(named: main_page)))
end
