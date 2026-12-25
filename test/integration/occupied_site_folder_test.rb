# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class OccupiedSiteFolderTest < Minitest::Test
  RELEASE = RDoculous::SiteFolder.new(["v1.2"])

  def test_is_occupied_once_the_site_has_a_file_or_folder_at_it = Dir.mktmpdir do |site|
    refute RELEASE.occupied?(site)
    File.write(File.join(site, "v1.2"), "")
    assert RELEASE.occupied?(site)
  end

  def test_is_never_occupied_at_the_root = Dir.mktmpdir { refute RDoculous::SiteFolder::ROOT.occupied?(it) }
end
