# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/repository"

class ReleasesTest < Minitest::Test
  def test_has_the_newest_release_of_each_minor_version_newest_first = assert_equal %w[v10.1.0 v1.10.0 v1.9.10 v0.1.0], labels(%w[v0.1.0 v1.9.2 v1.10.0 v10.1.0 v1.9.10 v1.9.3])

  def test_s_latest_is_the_release_with_the_highest_version = assert_equal "v1.10.0", releases(%w[v1.9.10 v1.10.0]).latest.label

  def test_has_no_latest_without_a_release = assert_nil releases([]).latest

  private def labels(tags) = releases(tags).to_a.map(&:label)

  private def releases(tags)
    repository = Repository.new.commit
    tags.each { repository.git("tag", it) }
    RDoculous::Releases.new(RDoculous::Release.all(RDoculous::Git.new(repository.root)))
  ensure
    repository&.delete
  end
end
