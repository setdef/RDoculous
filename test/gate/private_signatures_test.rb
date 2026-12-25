# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

# RBS doesn't load a library's signatures from folders whose names start with an
# underscore.
class PrivateSignaturesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_only_the_signatures_of_rdoculous_and_its_version_are_public
    public_signatures = Dir.glob("sig/**/*.rbs", base: ROOT).grep_v(%r{\Asig/(_internal|external)/})

    assert_equal %w[sig/rdoculous.rbs sig/rdoculous/version.rbs], public_signatures.sort, "A private signature goes under sig/_internal/"
  end
end
