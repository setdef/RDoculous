# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class NoSelectionTest < Minitest::Test
  def test_admits_no_tag = assert_empty RDoculous::NoSelection::NONE.admitted(tags)

  def test_gives_no_tag_a_folder = assert_equal({}, RDoculous::NoSelection::NONE.folders(tags))

  private def tags = %w[1.0.0 1.1.0].map { RDoculous::Release::Tag.new("v#{it}", it) }
end
