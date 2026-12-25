# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

# File.absolute_path gives long names on Windows alone, so a stand-in for it
# gives them here.
class LongPathTest < Minitest::Test
  LONG_NAMES = { "RUNNER~1" => "runneradmin", "DOCUME~1" => "Documents" }.freeze

  def test_names_each_folder_of_the_path_by_its_long_name = assert_equal "/Users/runneradmin/Documents/a.md", long_path("/Users/RUNNER~1/DOCUME~1/a.md")

  private def long_path(path) = RDoculous::LongPath.of(path, absolute: -> (name, folder) { File.join(folder, LONG_NAMES.fetch(name, name)) })
end
