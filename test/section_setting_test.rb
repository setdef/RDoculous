# frozen_string_literal: true

require_relative "test_helper"

class SectionSettingTest < Minitest::Test
  def test_gives_a_section_with_a_path = assert_equal RDoculous::Section.new(title: "Guides", pattern: RDoculous::PathPattern.new(text: "docs/**")), of(%(section "Guides" path="docs/**"\n))

  def test_gives_a_catch_all_section_without_a_path = assert_equal RDoculous::CatchAllSection.new(title: "Learn More"), of(%(section "Learn More"\n))

  def test_is_titled_by_its_setting_s_first_argument = assert_equal "Guides", of(%(section "Guides" "More" path="docs/**"\n)).title

  private def of(text) = RDoculous::SectionSetting.new(RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(text).nodes.fetch(0)), RDoculous::Calls::NONE).section
end
