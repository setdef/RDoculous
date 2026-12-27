# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class PublishableFilesTest < Minitest::Test
  FILES = RDoculous::PublishableFiles.new(listed: ["docs/chart.png", "docs/my chart.png", "old.html"], sources: RDoculous::Sources::DEFAULT.with(excluded: [RDoculous::PathPattern.new(text: "old.html")]))

  def test_has_the_files_of_the_version_that_the_settings_don_t_exclude = assert_equal %w[docs/chart.png], FILES.among(%w[docs/chart.png old.html about.html])

  def test_has_a_path_from_the_project_s_root_to_each_file = assert_equal %w[docs/chart.png docs/my%20chart.png], %w[docs/chart.png docs/my%20chart.png].map { FILES.from_project(it) }

  def test_has_no_path_to_an_excluded_or_a_missing_file = assert_equal [nil, nil], %w[old.html about.html].map { FILES.from_project(it) }
end
