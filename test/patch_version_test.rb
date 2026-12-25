# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class PatchVersionTest < Minitest::Test
  def test_is_the_segments_of_a_version_s_release = assert_equal RDoculous::PatchVersion.new([1, 2, 3]), patch("1.2.3")

  def test_is_equal_for_equal_versions = assert_equal [patch("1")] * 3, %w[1 1.0 1.0.0].map { patch(it) }

  def test_names_the_folder_of_a_version_of_fewer_segments_with_three = assert_equal [RDoculous::SiteFolder.new(["v1.0.0"])] * 3, %w[1 1.0 1.0.0].map { patch(it).folder }

  def test_names_the_folder_of_a_version_of_zeros_v0_0_0 = assert_equal [RDoculous::SiteFolder.new(["v0.0.0"])] * 2, %w[0 0.0.0.0].map { patch(it).folder }

  def test_keeps_a_fourth_segment_that_isn_t_0 = assert_equal [RDoculous::PatchVersion.new([1, 2, 3, 4]), RDoculous::PatchVersion.new([1, 2, 3])], %w[1.2.3.4 1.2.3.0].map { patch(it) }

  def test_leaves_out_a_prerelease = assert_equal [RDoculous::PatchVersion.new([1, 3])] * 3, %w[1.3.0.rc1 1.3.0-beta.1 1.3a].map { patch(it) }

  def test_reads_segments_as_numbers = assert_equal RDoculous::PatchVersion.new([1, 2, 3]), patch("01.02.03")

  def test_names_its_folder_v_and_its_segments = assert_equal RDoculous::SiteFolder.new(["v1.10.3"]), RDoculous::PatchVersion.new([1, 10, 3]).folder

  private def patch(version) = RDoculous::PatchVersion.of(Gem::Version.new(version))
end
