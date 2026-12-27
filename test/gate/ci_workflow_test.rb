# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require_relative "../test_helper"

# CI does its work once for what a release ships
# (docs/contributors/releasing.md).
class CIWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))

  # YAML 1.1 reads the key `on` as true.
  def test_no_tag_that_cutter_makes_starts_a_run = assert_equal %w[v1.0.0], WORKFLOW.fetch(true).dig("push", "tags")
end
