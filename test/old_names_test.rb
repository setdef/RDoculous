# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "test_helper"

class OldNamesTest < Minitest::Test
  def test_lists_the_folders_in_one_message = assert_equal <<~TEXT, report("trunk/Shop" => "trunk/shop", "trunk/Docs" => "trunk/docs")
    rdoculous: each of these folders kept its old name, because the system didn't let this build rename it. On a server that tells case apart, as most do, links to the folder lead nowhere. Another program, such as a web server, can have a file in it open, or a terminal can be open in it. Close the program or the terminal, and the next build gives the folder its new name:
      /site/trunk/Docs, which is docs in the links
      /site/trunk/Shop, which is shop in the links
  TEXT

  def test_says_nothing_without_a_folder = assert_empty report({})

  private def report(names)
    err = StringIO.new
    changes = names.map { |old, new| RDoculous::NameChange.new(folder: "/site", old:, new:) }
    RDoculous::OldNames.new(changes:).report_to(RDoculous::Console.new(out: StringIO.new, err:))
    err.string
  end
end
