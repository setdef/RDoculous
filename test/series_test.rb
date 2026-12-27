# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SeriesTest < Minitest::Test
  def test_gives_the_first_tag_of_each_series_its_folder = assert_equal({ "v1.2.3" => "v1.2", "v1.10.0" => "v1.10" }, folders(%w[v1.2.3 v1.10.0 v1.2.2]))

  def test_gives_a_tag_of_one_segment_the_folder_of_its_minor_version = assert_equal({ "v1" => "v1.0" }, folders(%w[v1]))

  def test_gives_no_folder_without_tags = assert_empty folders([])

  private def folders(names) = RDoculous::Series.new(RDoculous::MinorVersion).folders(names.map { RDoculous::Release::Tag.new(it, it.delete_prefix("v")) }).to_h { |tag, folder| [tag.name, folder.path] }
end
