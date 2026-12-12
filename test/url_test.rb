# frozen_string_literal: true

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

  private def url(text, page: "a.html") = RDoculous::Url.new(text:, page:)
end
