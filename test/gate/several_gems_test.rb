# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "yaml"
require_relative "../test_helper"

# Each app, run from its archive, builds a repository with several gems
# (docs/contributors/building-the-app.md).
class SeveralGemsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  SEVERAL_GEMS = File.join(ROOT, "test/support/several_gems.rb")

  def test_passes_a_command_that_builds_the_site_of_each_gem
    output, status = run_with(Gem.ruby, File.join(ROOT, "exe/rdoculous"))

    assert_predicate status, :success?, output
  end

  def test_fails_a_command_that_fails = refute_predicate run_with(Gem.ruby, "-e", "exit 1").last, :success?

  def test_fails_a_command_that_passes_without_building_the_sites
    output, status = run_with(Gem.ruby, "-e", "")

    refute_predicate status, :success?
    assert_includes output, "no site for api and cart"
  end

  { "ci.yml" => "app", "macos.yml" => "app" }.each do |workflow, job|
    define_method("test_#{workflow.delete_suffix('.yml')}_has_each_app_build_them") do
      steps = YAML.safe_load_file(File.join(ROOT, ".github/workflows", workflow)).dig("jobs", job, "steps")

      assert_includes steps.find { it["name"] == "Run the app from its archive" }["run"], %(/app/test/support/#{File.basename(SEVERAL_GEMS)}" "${app}")
    end
  end

  private def run_with(*command) = Open3.capture2e(Gem.ruby, SEVERAL_GEMS, *command)
end
