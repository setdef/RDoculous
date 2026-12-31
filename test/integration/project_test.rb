# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/rdoc_choice"
require_relative "../support/shop"

class ProjectTest < Minitest::Test
  # A release is on a site only when it has docs.
  README = { "README.md" => "# Shop\n" }.freeze

  def test_is_the_repository_that_holds_a_folder = assert_equal Shop.repository.root, project.root

  def test_is_named_for_the_repository_s_folder = assert_equal File.basename(Shop.repository.root), project.name.to_s

  def test_has_trunk_then_the_highest_release_of_each_minor_version_highest_first = assert_equal %w[trunk v1.3.0-rc.1 v1.2.1 v1.1.0], project.versions.map(&:label)

  def test_s_latest_release_is_its_highest_that_isn_t_a_prerelease = assert_equal "v1.2.1", project.latest.label

  def test_puts_its_latest_release_in_the_latest_folder_when_a_prerelease_has_its_minor_version_s
    repository = Repository.new.write(README).commit(tag: "v1.5.0").commit(tag: "v1.5.1.rc1")
    project = RDoculous::Project.new(RDoculous::GitCheckout.new(root: repository.root))

    assert_equal [%w[trunk trunk], %w[v1.5.1.rc1 v1.5], %w[v1.5.0 latest]], project.versions.map { [it.label, it.folder.path] }
    assert_same project.versions.last, project.latest
  ensure
    repository&.delete
  end

  def test_has_a_folder_for_each_release_with_versions_patch
    repository = Repository.new.write(README.merge(RDoculous::SettingsFile::PATH => "versions patch\n")).commit(tag: "v1.0.0").commit(tag: "v1.0.1.rc1").commit(tag: "v1.0.1")
    project = RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc"))

    assert_equal [%w[trunk trunk], %w[v1.0.1 v1.0.1], %w[v1.0.0 v1.0.0]], project.versions.map { [it.label, it.folder.path] }
  ensure
    repository&.delete
  end

  def test_has_only_trunk_as_its_latest_version_with_versions_trunk
    repository = Repository.new.write(README.merge(RDoculous::SettingsFile::PATH => "versions trunk\n")).commit(tag: "v1.0.0")
    project = RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc"))

    assert_equal [%w[trunk trunk]], project.versions.map { [it.label, it.folder.path] }
    assert_same project.versions.first, project.latest
  ensure
    repository&.delete
  end

  def test_has_only_its_latest_release_in_latest_with_versions_latest
    repository = Repository.new.write(README.merge(RDoculous::SettingsFile::PATH => "versions latest\n")).commit(tag: "v1.0.0").commit(tag: "v1.1.0").commit(tag: "v1.2.0.rc1")
    project = RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc"))

    assert_equal [%w[v1.1.0 latest]], project.versions.map { [it.label, it.folder.path] }
    assert_same project.versions.first, project.latest
  ensure
    repository&.delete
  end

  def test_has_only_trunk_with_versions_latest_before_its_first_release
    repository = Repository.new.write(README.merge(RDoculous::SettingsFile::PATH => "versions latest\n")).commit
    project = RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc"))

    assert_equal [%w[trunk trunk]], project.versions.map { [it.label, it.folder.path] }
  ensure
    repository&.delete
  end

  def test_s_latest_release_is_one_of_its_versions
    project = self.project

    assert_includes project.versions, project.latest
  end

  def test_s_latest_version_is_trunk_before_its_first_release
    repository = Repository.new.write(README).commit
    project = RDoculous::Project.new(RDoculous::GitCheckout.new(root: repository.root))

    assert_equal "trunk", project.latest.label
    assert_includes project.versions, project.latest
  ensure
    repository&.delete
  end

  def test_reads_a_folder_that_no_repository_holds_as_rdoc_reads_it = Dir.mktmpdir do |folder|
    File.binwrite(File.join(folder, "Gemfile"), "source \"https://rubygems.org\"\n")
    project = RDoculous::Project.of(RDoculous::Checkout.at(folder, output: File.join(folder, "tmp/site")))

    assert_equal [RDoculous::RealFolder.of(folder).path, %w[trunk], { "Gemfile" => "source \"https://rubygems.org\"\n" }], [project.root, project.versions.map(&:label), RDocChoice.files(project.versions.first)]
  end

  def test_stops_at_a_repository_that_git_can_t_read
    repository = Repository.new

    assert_raises(RDoculous::Error) { RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc")).versions.first.listed }
  ensure
    repository&.delete
  end

  private def project = RDoculous::Project.of(RDoculous::Checkout.at(File.join(Shop.repository.root, "doc"), output: "doc"))
end
