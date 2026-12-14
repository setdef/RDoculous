# frozen_string_literal: true

require_relative "test_helper"

class ThemePartialsTest < Minitest::Test
  Store = Struct.new(:all_classes_and_modules)

  ALIKI_CLASSES = File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "lib/rdoc/generator/template/aliki/_sidebar_classes.rhtml")

  # What Aliki's and RDoculous's lists of classes read from the theme.
  class Rendering
    def initialize = @classes = %w[Shop]

    def rel_prefix = "../.."

    def generate_class_index_content(classes, prefix) = "<ul>#{classes.join} #{prefix}</ul>"

    def contents(_prefix, _current) = Struct.new(:closes_other_sections?).new(false)

    def page = binding
  end

  def test_renders_a_partial_that_rdoculous_doesn_t_change_as_aliki_has_it = assert_equal ["_footer.rhtml"], partials(%w[Shop]).rendering("_footer.rhtml")

  def test_renders_rdoculous_s_switcher_and_script_after_aliki_s_header = assert_equal ["_header.rhtml", "#{RDoculous::Theme::FOLDER}/_versions.rhtml", "#{RDoculous::Theme::FOLDER}/_user_content.rhtml"], partials(%w[Shop]).rendering("_header.rhtml")

  def test_renders_rdoculous_s_lists_of_pages_in_place_of_aliki_s = assert_equal ["#{RDoculous::Theme::FOLDER}/_sidebar_pages.rhtml"], partials(%w[Shop]).rendering("_sidebar_pages.rhtml")

  def test_renders_rdoculous_s_list_of_classes_when_the_store_has_any = assert_equal ["#{RDoculous::Theme::FOLDER}/_sidebar_classes.rhtml"], partials(%w[Shop]).rendering("_sidebar_classes.rhtml")

  # A move of RDoc's pin that changes Aliki's list of classes fails this, so
  # RDoculous's list keeps up with it.
  def test_renders_the_list_of_classes_as_aliki_does = assert_equal rendered(ALIKI_CLASSES), rendered("#{RDoculous::Theme::FOLDER}/_sidebar_classes.rhtml")

  def test_declares_the_license_and_copyright_of_aliki_s_list_of_classes_that_it_copies
    header = File.read(File.join(RDoculous::Theme::FOLDER, "_sidebar_classes.rhtml"))[/\A<%#.*?%>/m]

    assert_equal({ "SPDX-FileCopyrightText" => "Stan Lo", "SPDX-License-Identifier" => "MIT" }, header.scan(/^ *(SPDX-[\w-]+): (.+)$/).to_h)
  end

  def test_renders_nothing_for_aliki_s_list_of_classes_when_the_store_has_none = assert_empty partials([]).rendering("_sidebar_classes.rhtml")

  def test_changes_the_same_partials_whether_or_not_the_store_has_classes = assert_equal partials(%w[Shop]).rendering("_header.rhtml"), partials([]).rendering("_header.rhtml")

  private def rendered(path) = ERB.new(File.read(path), trim_mode: "-").result(Rendering.new.page).gsub(/>\s+</, "><").strip

  private def partials(classes) = RDoculous::Theme::Partials.of(Store.new(classes))
end
