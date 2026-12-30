# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

class HostingOfVersionsTest < Minitest::Test
  def setup = @repository = Repository.new.write("README.md" => "# Shop\n").commit(tag: "v1.0.0").commit

  def teardown = @repository.delete

  def test_leads_trunk_s_files_to_the_commit = add("origin", "setdef").then { assert_equal "https://codeberg.org/setdef/shop/src/#{@repository.git('rev-parse', 'HEAD').chomp}/README.md", readmes.first }

  def test_leads_a_release_s_files_to_its_tag = add("origin", "setdef").then { assert_equal "https://codeberg.org/setdef/shop/src/v1.0.0/README.md", readmes.last }

  def test_leads_the_files_of_a_project_in_a_folder_through_the_folder
    add("origin", "setdef")
    @repository.write("gems/cart/README.md" => "# Cart\n").commit(tag: "v1.1.0")
    checkout = RDoculous::GitCheckout.new(root: File.join(@repository.root, "gems/cart"))

    assert_equal "https://codeberg.org/setdef/shop/src/v1.1.0/gems/cart/README.md", RDoculous::Project.new(checkout).latest.hosting.file("README.md")
  end

  def test_takes_the_remote_that_the_branch_follows
    add("origin", "fork")
    add("upstream", "setdef")
    @repository.git("config", "branch.trunk.remote", "upstream")

    assert_equal "https://codeberg.org/setdef/shop/src/v1.0.0/README.md", readmes.last
  end

  def test_takes_origin_on_no_branch
    add("other", "fork")
    add("origin", "setdef")
    @repository.git("checkout", "--quiet", "--detach")

    assert_equal "https://codeberg.org/setdef/shop/src/v1.0.0/README.md", readmes.last
  end

  def test_leads_no_file_anywhere_without_a_remote = assert_equal [nil, nil], readmes

  def test_leads_a_release_s_files_to_its_whole_tag
    add("origin", "setdef")
    @repository.git("tag", "url/v0.17.1")
    release = project(releases: RDoculous::Settings::DEFAULT.releases.with(tags: RDoculous::ReleaseTags.of(%w[url/v*]))).versions.last

    assert_equal ["v0.17.1", "https://codeberg.org/setdef/shop/src/url/v0.17.1/README.md"], [release.label, release.hosting.file("README.md")]
  end

  private def project(**settings) = RDoculous::Project.new(RDoculous::GitCheckout.at(@repository.root), settings: RDoculous::Settings::DEFAULT.with(**settings))

  private def add(remote, owner) = @repository.git("remote", "add", remote, "https://codeberg.org/#{owner}/shop.git")

  private def readmes = RDoculous::Project.of(RDoculous::GitCheckout.at(@repository.root)).versions.map { it.hosting.file("README.md") }
end
