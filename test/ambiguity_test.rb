# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "selma"
require_relative "test_helper"

class AmbiguityTest < Minitest::Test
  AMBIGUOUS = "<frameset><script>1</script></frameset>"

  def test_matches_the_error_selma_gives_for_ambiguous_html
    error = assert_raises(RuntimeError) { Selma::Rewriter.new.rewrite(AMBIGUOUS) }

    assert_match RDoculous::HtmlPage::Ambiguity::SIGNAL, error.message
  end

  def test_gives_what_the_block_gives = assert_equal "x", RDoculous::HtmlPage::Ambiguity.guard("a.html") { "x" }

  def test_stops_the_build_with_the_origin_and_selmas_message
    error = assert_raises(RDoculous::Error) { RDoculous::HtmlPage::Ambiguity.guard("README.md") { Selma::Rewriter.new.rewrite(AMBIGUOUS) } }

    assert_equal %(README.md has HTML that a browser could read in more than one way, so RDoculous can't read it: ParsingAmbiguity(ParsingAmbiguityError { on_tag_name: "script" })), error.message
  end

  def test_gives_what_to_do_otherwise_selma_s_message = assert_equal %(Otherwise: ParsingAmbiguity(ParsingAmbiguityError { on_tag_name: "script" })), RDoculous::HtmlPage::Ambiguity.tolerate(-> (reason) { "Otherwise: #{reason}" }) { Selma::Rewriter.new.rewrite(AMBIGUOUS) }

  def test_leaves_other_errors_alone = assert_instance_of RuntimeError, assert_raises(RuntimeError) { RDoculous::HtmlPage::Ambiguity.guard("a.html") { raise "other" } }

  def test_leaves_an_error_alone_that_only_mentions_the_ambiguity_later = assert_instance_of(
    RuntimeError,
    assert_raises(RuntimeError) { RDoculous::HtmlPage::Ambiguity.guard("a.html") { raise "other ParsingAmbiguity(x)" } }
  )
end
