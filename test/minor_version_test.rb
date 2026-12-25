# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class MinorVersionTest < Minitest::Test
  def test_is_the_first_two_segments_of_a_version = assert_equal RDoculous::MinorVersion.new(1, 2), minor("1.2.3.4")

  def test_has_a_minor_of_0_for_a_version_of_one_segment = assert_equal [RDoculous::MinorVersion.new(1, 0)] * 3, %w[1 1.0.0 1.rc1].map { minor(it) }

  def test_is_0_0_for_a_version_of_zeros = assert_equal [RDoculous::MinorVersion.new(0, 0)] * 2, %w[0 0.0.0].map { minor(it) }

  def test_leaves_out_a_prerelease = assert_equal [RDoculous::MinorVersion.new(1, 2)] * 3, %w[1.2.rc1 1.2.0-beta.1 1.2a].map { minor(it) }

  def test_reads_segments_as_numbers = assert_equal RDoculous::MinorVersion.new(1, 2), minor("01.02.3")

  def test_names_its_folder_vmajor_minor = assert_equal RDoculous::SiteFolder.new(["v1.10"]), RDoculous::MinorVersion.new(1, 10).folder

  private def minor(version) = RDoculous::MinorVersion.of(Gem::Version.new(version))
end
