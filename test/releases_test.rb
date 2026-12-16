# frozen_string_literal: true

require_relative "test_helper"

class ReleasesTest < Minitest::Test
  def test_has_the_newest_release_of_each_minor_version_newest_first = assert_equal %w[v10.1.0 v1.10.0 v1.9.10 v0.1.0], names(%w[v10.1.0 v1.10.0 v1.9.10 v1.9.3 v1.9.2 v0.1.0])

  def test_puts_each_release_s_docs_in_its_minor_version_s_folder = assert_equal [RDoculous::SiteFolder.new(["v1.9"])], releases(%w[v1.9.10]).values

  private def names(tags) = releases(tags).keys.map(&:name)

  private def releases(tags) = RDoculous::Releases.new(tags.map { RDoculous::Release::Tag.new(it) }).to_h
end
