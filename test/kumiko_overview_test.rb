# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parsed"

class KumikoOverviewTest < Minitest::Test
  def test_lists_the_constants_of_every_section = assert_equal %w[::MAX], overview.constants.map(&:code)

  def test_lists_the_attributes_of_every_section = assert_equal %w[#capacity #leaf #temperature], overview.attributes.map(&:code)

  def test_shelves_the_methods_of_a_type_by_visibility_public_first = assert_equal(
    [["Public", %w[#<=> #brew #make_tea]], ["Protected", %w[#history]]],
    overview.shelves("instance").map { [it.title, it.routines.map(&:code)] }
  )

  def test_shelves_the_methods_of_every_section_together = assert_equal %w[#<=> #brew #make_tea], overview.shelves("instance").first.routines.map(&:code)

  def test_leaves_out_a_visibility_without_methods = assert_equal %w[Public], overview.shelves("class").map(&:title)

  def test_has_no_shelf_of_a_type_without_methods = assert_empty RDoculous::Theme::Kumiko::Overview.new(RDoculous::ClassPage::Chapter.all(Parsed.store.find_class_named("Teapot::Cup"))).shelves("class")

  private def overview = RDoculous::Theme::Kumiko::Overview.new(RDoculous::ClassPage::Chapter.all(Parsed.kettle))
end
