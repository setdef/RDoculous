# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class IndexTemplateTest < Minitest::Test
  PATH = "docs/.front-page.html.erb"

  TRUNK = RDoculous::Index::Entry.new(name: "trunk", href: "trunk/index.html", folder: RDoculous::SiteFolder.new(["trunk"]), latest: true, semver: nil, gem_version: nil)

  def test_renders_the_project_s_template_with_the_locals = assert_equal "Shop: trunk v1.2\n", render("<%= name %>: <%= versions.join(\" \") %>\n")

  def test_stops_with_the_line_of_the_template_that_raised = assert_equal(
    "#{PATH}:2: undefined local variable or method 'title' for main",
    failure("<h1>\n<%= title %>\n</h1>\n")
  )

  def test_stops_with_the_line_of_the_template_that_called_what_raised = assert_match(/\A#{Regexp.escape(PATH)}:3: index 5 outside of array bounds/, failure("<ul>\n\n<%= versions.fetch(5) %>\n"))

  def test_stops_with_the_innermost_line_of_the_template_that_raised = assert_match(/\A#{Regexp.escape(PATH)}:3: undefined method 'size' for nil/, failure("<ul>\n<%- versions.each do |version| -%>\n<%= nil.size %>\n<%- end -%>\n"))

  def test_stops_with_the_line_of_ruby_that_doesn_t_parse = assert_match(/\A#{Regexp.escape(PATH)}:2: syntax errors? found/, failure("<ul>\n<%= ) %>\n</ul>\n"))

  def test_reports_an_error_that_no_line_raised_by_its_message_alone = assert_equal "The disk is full.", RDoculous::IndexTemplate::Failure.new(PATH, IOError.new("The disk is full.")).message

  def test_renders_rdoculous_s_own_list_of_versions_without_a_project_s_template = assert_includes(
    RDoculous::IndexTemplate::DEFAULT.render(name: "Shop", versions: [TRUNK], style_sheets: ["trunk/rdoculous.css"], scheme_scripts: [], canonical_url: nil, libraries: "libraries", markdown_actions: ""),
    %(<link href="trunk/rdoculous.css" rel="stylesheet">)
  )

  def test_has_no_file_of_the_project_for_rdoculous_s_own_template = assert_nil RDoculous::IndexTemplate::DEFAULT.path

  private def render(text) = RDoculous::IndexTemplate.of(PATH, text).render(name: "Shop", versions: %w[trunk v1.2], style_sheets: [])

  private def failure(text) = assert_raises(RDoculous::Error) { render(text) }.message
end
