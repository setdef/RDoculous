# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class TreeEntryTest < Minitest::Test
  EMPTY_BLOB = "e69de29bb2d1d6434b8b29ae775ad8c2e48c5391"

  def test_reads_a_path_with_a_space_and_a_tab_whole = assert_equal RDoculous::TreeEntry.new(mode: "100644", id: EMPTY_BLOB, path: "doc/a b\tc.md"), RDoculous::TreeEntry.parse("100644 blob #{EMPTY_BLOB}\tdoc/a b\tc.md")
end
