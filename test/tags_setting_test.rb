# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class TagsSettingTest < Minitest::Test
  def test_gives_the_releases_of_tags_in_its_values = assert_equal RDoculous::ReleaseTags.of(%w[usage_lib/v* usage-lib/v*]), setting(%(tags "usage_lib/v*" "usage-lib/v*"\n)).release_tags

  def test_faults_a_value_without_one_star_at_its_end = assert_equal ["v", "v*-rc", "*v", "v**", "*/v*", ""], faulted(%(tags "v*" "v" "v*-rc" "*v" "v**" "*/v*" ""\n))

  def test_faults_nothing_in_values_with_one_star_at_their_end = assert_empty faulted(%(tags "*" "url/v*"\n))

  def test_says_what_a_value_has_to_be = assert_equal ['tags takes the name of a release\'s tag with one * where its version goes, at the end, such as "v*", and "url/v" isn\'t one'], setting(%(tags "url/v"\n)).faults.map(&:message)

  private def setting(text) = RDoculous::TagsSetting.in(Ferro::Kdl::KdlDocument.parse(text)).fetch(0)

  private def faulted(text) = setting(text).faults.map { it.message[/and "(.*)" isn't one\z/, 1] }
end
