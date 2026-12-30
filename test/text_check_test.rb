# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class TextCheckTest < Minitest::Test
  def test_finds_a_form_of_tags_without_one_star_at_its_end = assert_equal ["v", "v*-rc", "*v", "v**", "*/v*", ""], wrong(%(tags "v*" "v" "v*-rc" "*v" "v**" "*/v*" "" "*" "url/v*"\n))

  def test_finds_an_oldest_version_that_rubygems_can_t_read = assert_equal ["v1.0.0"], wrong(%(oldest-version "v1.0.0"\n))

  def test_finds_a_canonical_root_that_isn_t_an_address = assert_equal ["docs/"], wrong(%(canonical-root "docs/"\n))

  def test_finds_a_pattern_of_gems_that_leads_to_the_root_or_out_of_it = assert_equal [".", "../shop", "/srv/shop", "gems/../.."], wrong(%(gems "." "../shop" "gems/*" "./libs/" "/srv/shop" "gems/../.."\n))

  def test_finds_nothing_in_a_file_without_the_settings = assert_empty faults(%(name "Shop"\n))

  def test_says_what_the_text_has_to_be = assert_equal(
    ["tags takes the name of a release's tag with one * where its version goes, at the end, such as \"v*\", and \"url/v\" isn't one", "gems takes patterns of folders inside the project's root, and \"..\" isn't one"],
    faults(%(gems ".."\ntags "url/v"\n)).map(&:message)
  )

  private def faults(text) = Ferro::Kdl::KdlDocument.parse(text).then { |document| RDoculous::TextCheck::ALL.flat_map { it.faults(document) } }

  private def wrong(text) = faults(text).map { it.message[/, and "(.*)" isn't one\z/, 1] }
end
