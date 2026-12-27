# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class OptionPathsTest < Minitest::Test
  FILES = %w[CNAME static.md static/CNAME static/img/logo.png statics/CNAME].freeze

  def test_covers_the_files_of_a_folder_at_any_depth = assert_equal %w[static/CNAME static/img/logo.png], among("static")

  def test_covers_one_file = assert_equal %w[static/img/logo.png], among("static/img/logo.png")

  def test_covers_every_file_with_the_project_s_root = assert_equal FILES, among(".")

  def test_reads_a_path_however_it_is_written = assert_equal %w[static/img/logo.png], among("./static//img/")

  def test_covers_no_file_with_a_path_out_of_the_project = assert_empty among("../static")

  def test_takes_a_character_that_a_pattern_would_for_itself = assert_empty among("stat*")

  def test_covers_no_file_without_a_path = assert_empty among

  private def among(*paths) = RDoculous::OptionPaths.new(paths:).among(FILES)
end
