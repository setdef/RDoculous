# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class WrittenNamesTest < Minitest::Test
  def test_has_the_names_that_stand_alone_or_in_braces_and_none_with_a_wildcard_or_divided_by_braces = assert_equal [true, true, false, false, false], [".config/.env", "{.config,docs}/{.env,a}", ".config/*", ".con*/.env", ".{config,github}/.env"].map { RDoculous::WrittenNames.new(pattern: it).all?(%w[.config .env]) }

  def test_has_every_one_of_no_names = assert RDoculous::WrittenNames.new(pattern: "docs").all?([])
end
