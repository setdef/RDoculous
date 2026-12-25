# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class MajorVersionTest < Minitest::Test
  def test_is_the_first_segment_of_a_version = assert_equal [RDoculous::MajorVersion.new(1)] * 3, %w[1.2.3.4 1 01.9].map { major(it) }

  def test_is_0_for_a_version_of_zeros = assert_equal [RDoculous::MajorVersion.new(0)] * 3, %w[0 0.0.0 0.9.1].map { major(it) }

  def test_leaves_out_a_prerelease = assert_equal [RDoculous::MajorVersion.new(2)] * 3, %w[2.0.0.rc1 2.0.0-beta.1 2.a].map { major(it) }

  def test_names_its_folder_vmajor = assert_equal RDoculous::SiteFolder.new(["v10"]), RDoculous::MajorVersion.new(10).folder

  private def major(version) = RDoculous::MajorVersion.of(Gem::Version.new(version))
end
