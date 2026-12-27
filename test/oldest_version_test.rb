# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class OldestVersionTest < Minitest::Test
  def test_admits_a_release_of_a_higher_version = assert oldest("1.0.0").admits?(tag("v1.0.1"))

  def test_admits_a_release_of_an_equal_version_however_the_tag_writes_it = assert oldest("1.0.0").admits?(tag("v1"))

  def test_leaves_out_a_release_of_a_lower_version = refute oldest("1.0.0").admits?(tag("v0.9.9"))

  def test_leaves_out_a_prerelease_of_the_oldest_version = refute oldest("1.0.0").admits?(tag("v1.0.0.rc1"))

  def test_admits_a_prerelease_when_the_oldest_version_is_one_too = assert oldest("1.0.0.rc1").admits?(tag("v1.0.0.rc2"))

  def test_orders_versions_as_rubygems_does = refute oldest("1.10.0").admits?(tag("v1.9.10"))

  def test_reads_a_version_as_rubygems_does = assert_equal %w[1.0.0 1.0.0.pre.beta.1], %w[1.0.0 1.0.0-beta.1].map { RDoculous::OldestVersion.of(it).version.to_s }

  def test_is_readable_when_rubygems_reads_the_text_as_a_version = assert_equal [true, true, true], %w[1 1.0.0 2.0.0.rc1].map { RDoculous::OldestVersion.readable?(it) }

  def test_is_unreadable_when_rubygems_can_t_read_the_text_as_a_version = assert_equal [false, false, false], %w[v1.0.0 latest 1..0].map { RDoculous::OldestVersion.readable?(it) }

  def test_is_unreadable_when_the_text_is_empty_or_only_spaces = assert_equal [false, false], ["", "  "].map { RDoculous::OldestVersion.readable?(it) }

  def test_admits_every_release_without_an_oldest_version = assert_equal [true, true], %w[v0.0.0.a v99.0.0].map { RDoculous::NoOldestVersion::NONE.admits?(tag(it)) }

  private def oldest(text) = RDoculous::OldestVersion.of(text)

  private def tag(name) = RDoculous::Release::Tag.new(name, name.delete_prefix("v"))
end
