# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SourcesTest < Minitest::Test
  def test_takes_every_signature_in_sig_as_a_file_of_the_reference = assert_equal [true, true, false], %w[sig/shop/cart.rbs sig/examples/cart/app.rbs examples/cart/app.rbs].map { RDoculous::Sources.reference?(it) }

  def test_excludes_a_file_of_any_kind_that_a_pattern_covers = assert_equal [true, false], %w[docs/drafts/chart.png doc/chart.png].map { EXCLUDING.excludes?(it) }

  def test_excludes_nothing_by_default = refute RDoculous::Sources::DEFAULT.excludes?("AGENTS.md")

  EXCLUDING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: %w[AGENTS.md docs/drafts].map { RDoculous::PathPattern.new(text: it) })
end
