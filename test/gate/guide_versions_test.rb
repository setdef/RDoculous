# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require_relative "../test_helper"

# Cutter writes each version into the guides, in the commit that it releases, on
# the lines that .config/cutter.yml describes (docs/contributors/releasing.md).
# It releases nothing while it can't find one of them, and it leaves a line
# that isn't described at the version before.
class GuideVersionsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  GUIDES = %w[docs/how-to/check-your-docs.md docs/how-to/document-several-gems.md docs/how-to/install-rdoculous.md docs/how-to/publish-your-docs.md].freeze
  DESCRIBED = YAML.safe_load_file(File.join(ROOT, ".config/cutter.yml")).fetch("version-files").select { it.key?("before") }

  def test_cutter_writes_the_version_into_these_guides = assert_equal GUIDES, DESCRIBED.map { it.fetch("path") }.uniq.sort

  GUIDES.each do |path|
    define_method(:"test_cutter_finds_each_line_of_#{File.basename(path, '.md').tr('-', '_')}_that_gives_the_version") do
      lines = File.readlines(File.join(ROOT, path), chomp: true)
      found = DESCRIBED.select { it.fetch("path") == path }.map { |description| lines.find { it.match?(version_in(description)) } }

      assert_equal lines.grep(/#{Regexp.escape(RDoculous::VERSION)}/).sort, found.map(&:to_s).sort, "#{path} and version-files in .config/cutter.yml disagree"
    end
  end

  # As Cutter looks for it: the first line with these texts right before and
  # after a version, where an empty text is the line's start or end.
  private def version_in(description)
    before, after = description.values_at("before", "after").map { Regexp.escape(it) }
    /#{before.empty? ? '\A' : before}\d[\dA-Za-z.+-]*#{after.empty? ? '\z' : after}/
  end
end
