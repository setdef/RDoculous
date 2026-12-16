# frozen_string_literal: true

require_relative "test_helper"

class LatestFolderTest < Minitest::Test
  Version = Data.define(:folder)

  def test_is_no_part_of_the_site_when_it_is_the_latest_version_s_own_folder = assert_equal [], RDoculous::LatestFolder.parts(Version.new(RDoculous::LatestFolder::FOLDER), look: nil)

  def test_is_a_part_of_the_site_of_its_own_beside_the_latest_version_s_folder = assert_equal [RDoculous::LatestFolder::FOLDER], RDoculous::LatestFolder.parts(Version.new(RDoculous::SiteFolder.new(["v1.2"])), look: nil).map(&:folder)
end
