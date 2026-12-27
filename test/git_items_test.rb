# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class GitItemsTest < Minitest::Test
  def test_gives_utf_8_text_as_utf_8 = assert_equal ["README.md", "doc/guía.md"], items("README.md\0doc/guía.md\0")

  def test_gives_any_other_bytes_as_they_are = assert_equal ["test/caf\xE9.txt".b, "doc/guía.md"], items("test/caf\xE9.txt\0doc/guía.md\0")

  # git's output is bytes.
  private def items(output) = RDoculous::Git::Items.new(output.b).to_a
end
