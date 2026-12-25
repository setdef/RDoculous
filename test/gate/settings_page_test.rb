# frozen_string_literal: true

require_relative "../test_helper"

class SettingsPageTest < Minitest::Test
  PAGE = "docs/reference/settings.md"

  def test_the_settings_page_has_a_heading_for_every_setting
    settings = File.read(RDoculous::Schema::FILE).scan(/^\s*node (\S+)/).flatten.uniq

    assert_empty settings - File.read(PAGE).scan(/^#+ `(\S+)`$/).flatten, "#{PAGE} lacks these settings"
  end
end
