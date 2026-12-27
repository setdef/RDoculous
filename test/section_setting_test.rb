# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SectionSettingTest < Minitest::Test
  def test_gives_a_section_with_a_path = assert_equal RDoculous::Section.new(title: "Guides", pattern: RDoculous::PathPattern.new(text: "docs/**")), of(%(section "Guides" path="docs/**"\n))

  def test_has_no_mode_to_give_a_section_inside_no_other_section = assert_nil RDoculous::SectionSetting::Around::TOP.mode

  def test_gives_a_catch_all_section_without_a_path = assert_equal RDoculous::CatchAllSection.new(title: "Learn More"), of(%(section "Learn More"\n))

  def test_gives_a_section_the_file_types_of_its_with_files = assert_equal %w[.rb .js], of(%(section path="demos/**" with-files="rb,js"
)).file_rules.listed.extensions

  def test_gives_a_catch_all_section_the_file_types_of_its_with_files = assert_equal %w[.rb], of(%(section "Learn More" with-files="rb"
)).file_rules.listed.extensions

  def test_keeps_its_files_out_of_the_reference_only_when_its_setting_says_so = assert_equal [true, true, false, false], ["", " reference=#true", " reference=#false", %( path="examples/**" reference=#false)].map { of("section \"Examples\"#{it}\n").file_rules.references?("examples/cart.rb") }

  def test_is_titled_by_its_setting_s_first_argument = assert_equal "Guides", of(%(section "Guides" "More" path="docs/**"\n)).title

  def test_reads_its_groups_from_its_setting_in_order_from_its_folder = assert_equal(
    [["Tools", "docs/contributors/tools/**"], [nil, "docs/contributors/roles.md"]],
    of(%(section path="docs/contributors/**" {\n  group "Tools" path="tools/**"\n  group path="roles.md"\n}\n)).groups.all.map { [it.title, it.pattern.text] }
  )

  def test_reads_a_group_s_pattern_from_the_folders_before_its_section_s_first_wildcard = assert_equal(
    [true, true, false],
    of(%(section "Ready Reference" path="docs/{how-to,reference}/**" {\n  group "Payments" path="*/pay*"\n}\n)).groups.all.fetch(0).then { |group| %w[docs/how-to/pay-with-a-card.md docs/reference/payments.md how-to/pay-with-a-card.md].map { group.covers?(it) } }
  )

  def test_reads_a_group_s_pattern_written_from_the_root_inside_its_section_s_folder = refute of(%(section "Examples" path="examples/**" {\n  group "Apps" path="examples/app_*"\n}\n)).groups.all.fetch(0).covers?("examples/app_all_events/README.md")

  def test_gives_a_group_the_calls_inside_it_and_those_of_its_section = assert_equal(
    ["Hammers", "Roles"],
    of(%(section path="docs/**" {\n  call "contributors" "Roles"\n  group path="tools/**" {\n    call "tools" "Hammers"\n  }\n}\n)).groups.all.fetch(0).naming.calls.then { |calls| [calls.folder(%w[docs tools]), calls.folder(%w[docs contributors])] }
  )

  def test_keeps_a_group_s_calls_inside_it = assert_equal "Tools", of(%(section path="docs/**" {\n  group path="a/**" {\n    call "tools" "Hammers"\n  }\n}\n)).naming.calls.folder(%w[docs tools])

  def test_reads_a_call_s_path_from_its_section_s_folder = assert_equal "All Events App", of(%(section path="examples/**" {\n  call "app_all_events" "All Events App"\n}\n)).naming.calls.folder(%w[examples app_all_events])

  def test_reads_a_call_s_path_written_from_the_root_inside_its_section_s_folder = assert_equal "Examples", of(%(section path="examples/**" {\n  call "examples" "Demos"\n}\n)).naming.calls.folder(%w[examples])

  def test_reads_a_call_s_path_from_the_root_in_a_section_without_a_path = assert_equal "Detailed Info", of(%(section "Learn More" {\n  call "docs/reference" "Detailed Info"\n}\n)).naming.calls.folder(%w[docs reference])

  def test_reads_a_group_s_call_from_the_root_in_a_section_without_a_path = assert_equal "Hammers", of(%(section "Learn More" {\n  group path="docs/**" {\n    call "docs/tools" "Hammers"\n  }\n}\n)).groups.all.fetch(0).naming.calls.folder(%w[docs tools])

  def test_keeps_a_regex_call_inside_a_section = assert_equal "Chat", of(%(section path="examples/**" {\n  call (regex)#"^app_"# ""\n}\n)).naming.calls.folder(%w[examples app_chat])

  def test_reads_the_groups_of_a_section_without_a_path = assert_equal ["docs/contributors/**"], of(%(section "Learn More" {\n  group path="docs/contributors/**"\n}\n)).groups.all.map { it.pattern.text }

  def test_names_a_section_by_its_pages_without_a_mode = assert_equal RDoculous::Naming::PAGES, of(%(section path="docs/**"\n)).naming

  def test_names_a_section_by_its_files_with_mode_files = assert_equal RDoculous::Naming::Files.new(calls: RDoculous::Calls::NONE), of(%(section path="examples/**" mode="files"\n)).naming

  def test_names_a_catch_all_section_by_its_files_with_mode_files = assert_equal RDoculous::Naming::Files.new(calls: RDoculous::Calls::NONE), of(%(section "Learn More" mode="files"\n)).naming

  def test_names_a_group_as_its_section_names = assert_equal RDoculous::Naming::Files, of(%(section path="examples/**" mode="files" {\n  group "Apps" path="app_*"\n}\n)).groups.all.fetch(0).naming.class

  private def of(text) = RDoculous::SectionSetting.new(RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(text).nodes.fetch(0)), RDoculous::Calls::NONE).section
end
