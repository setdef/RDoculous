# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "yaml"
require_relative "../test_helper"
require_relative "../../tasks/notices/notices"

# Each gem written in Rust reads lengths as wide as Ruby has them
# (docs/contributors/building-the-app.md, "Lengths on Windows").
class LongStringsTest < Minitest::Test
  LONG_STRINGS = File.expand_path("../support/long_strings.rb", __dir__)

  # A gem that reads a wrong length can end the process, so each has its own.
  Notices::RustGem.app.map(&:name).each do |name|
    define_method("test_#{name}_reads_a_string_of_2_gib") do
      output, status = Open3.capture2e(Gem.ruby, LONG_STRINGS, name)

      assert_predicate status, :success?, output
    end
  end

  def test_ci_has_the_gems_of_each_app_read_one_too
    steps = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__)).dig("jobs", "app", "steps")

    assert_includes steps.find { it["name"] == "Run the app from its archive" }["run"], "/app/test/support/#{File.basename(LONG_STRINGS)}"
  end
end
