# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"
require_relative "../test_helper"

# Cutter writes each version into the guides before it releases it, on the
# lines that .config/cutter.yml describes. cutter lint fails when one of them is
# gone, and doesn't know of a line that isn't described, which would stay at the
# version before.
class GuideVersionsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  GUIDES = %w[docs/how-to/check-your-docs.md docs/how-to/install-rdoculous.md docs/how-to/publish-your-docs.md].freeze

  def test_cutter_writes_the_version_on_each_line_of_the_guides_that_gives_it
    output, status = Open3.capture2("cutter", "lint", "--places", "--json", chdir: ROOT)

    assert_predicate status, :success?, output
    written = JSON.parse(output).fetch("places").map { it.values_at("file", "line") }

    assert_equal lines_with_the_version, written.select { |file,| GUIDES.include?(file) }.sort
  end

  private def lines_with_the_version = GUIDES.flat_map do |guide|
    File.foreach(File.join(ROOT, guide)).with_index(1).filter_map { |line, number| [guide, number] if line.include?(RDoculous::VERSION) }
  end
end
