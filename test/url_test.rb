# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class UrlTest < Minitest::Test
  def test_leads_off_the_folder_with_a_scheme_that_holds_digits = assert_predicate url("web+app2://x"), :elsewhere?

  def test_leads_off_the_folder_from_the_root_of_the_server = assert_predicate url("/doc/a.png"), :elsewhere?

  def test_leads_within_the_folder_for_a_relative_path = refute_predicate url("doc/a.png"), :elsewhere?

  def test_leads_out_of_the_folder_by_a_target_that_starts_with_a_parent_folder
    assert_match RDoculous::Url::OUTSIDE, url("../a.png", page: "a.html").target
    assert_match RDoculous::Url::OUTSIDE, ".."
  end

  def test_leads_within_the_folder_by_a_name_that_holds_dots
    refute_match RDoculous::Url::OUTSIDE, url("..data.png").target
    refute_match RDoculous::Url::OUTSIDE, url("v1../logo.png").target
  end

  def test_targets_the_path_without_its_query_and_fragment_with_its_escapes_read = assert_equal "doc/my chart.png", url("my%20chart.png?x=1#top", page: "doc/guide_md.html").target

  def test_targets_the_page_itself_for_a_fragment_alone = assert_equal "doc/guide_md.html", url("#top", page: "doc/guide_md.html").target

  def test_targets_the_page_itself_for_a_query_alone = assert_equal "a.html", url("?x=1#y", page: "a.html").target

  def test_targets_a_path_whose_percent_signs_start_no_escape_as_written = assert_equal %w[i%size 50% a%2-%zz], %w[i%size 50% a%2-%zz].map { url(it).target }

  def test_reads_an_escape_beside_a_percent_sign_that_starts_none = assert_equal "50% café", url("50%%20caf%C3%a9").target

  def test_reads_an_escape_that_isn_t_utf_8_as_a_replacement_character = assert_equal "a\u{FFFD}.png", url("a%FF.png").target

  def test_leads_to_a_path_of_the_folder_alone = assert_equal [true, false, false], %w[../a.html#x b.html /a.html].map { url(it, page: "doc/guide.html").leads_to?(Set["a.html", "/a.html"]) }

  def test_leads_to_no_path_by_a_query_or_a_fragment_alone = assert_equal [false, false], %w[?x=1 #top].map { url(it, page: "a.html").leads_to?(Set["a.html"]) }

  private def url(text, page: "a.html") = RDoculous::Url.new(text:, page:)
end
