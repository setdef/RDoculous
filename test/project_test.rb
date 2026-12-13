# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/shop"

class ProjectTest < Minitest::Test
  def test_is_the_repository_that_holds_a_folder = assert_equal Shop.repository.root, project.root

  def test_is_named_for_the_repository_s_folder = assert_equal File.basename(Shop.repository.root), project.name

  def test_has_trunk_then_each_release_newest_first = assert_equal %w[trunk v1.2.1 v1.1.0], project.versions.map(&:label)

  def test_s_latest_release_is_its_newest = assert_equal "v1.2.1", project.latest.label

  def test_s_latest_release_is_one_of_its_versions
    project = self.project

    assert_includes project.versions, project.latest
  end

  def test_s_latest_version_is_trunk_before_its_first_release
    repository = Repository.new.commit
    project = RDoculous::Project.new(repository.root)

    assert_equal "trunk", project.latest.label
    assert_includes project.versions, project.latest
  ensure
    repository&.delete
  end

  def test_refuses_a_folder_that_no_repository_holds = Dir.mktmpdir do |folder|
    assert_raises(RDoculous::Error) { RDoculous::Project.at(folder) }
  end

  private def project = RDoculous::Project.at(File.join(Shop.repository.root, "doc"))
end
