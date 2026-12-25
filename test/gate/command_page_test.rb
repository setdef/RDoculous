# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../../tasks/command_page/command_page"

class CommandPageTest < Minitest::Test
  def test_the_command_s_page_says_what_its_spec_does = assert_equal(CommandPage.text, File.read(CommandPage::FILE), "Run `bundle exec rake command_page` to write #{CommandPage::FILE} again")
end
