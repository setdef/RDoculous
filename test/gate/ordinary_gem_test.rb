# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "uri"
require_relative "../test_helper"

# The gem that `gem build rdoculous.gemspec` writes would run RDoculous on the
# Ruby of whoever installs it, with its dependencies in their bundle, so nobody
# may publish it (docs/contributors/building-the-app.md).
class OrdinaryGemTest < Minitest::Test
  SPEC = Gem::Specification.load(File.expand_path("../../rdoculous.gemspec", __dir__))

  # Without --host, gem push sends the gem to this host, and asks for a login to
  # it first. No name under .invalid is ever anybody's (RFC 6761).
  def test_gem_push_can_send_it_to_no_server = assert_match(/\.invalid\z/, URI(SPEC.metadata.fetch("allowed_push_host")).host)
end
