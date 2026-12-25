# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/command_page/command_page"

class CommandPageTest < Minitest::Test
  def test_the_command_s_page_says_what_its_spec_does = assert_equal(CommandPage.text, File.read(CommandPage::FILE), "Run `bundle exec rake command_page` to write #{CommandPage::FILE} again")
end
