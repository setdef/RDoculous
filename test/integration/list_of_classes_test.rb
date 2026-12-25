# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class ListOfClassesTest < Minitest::Test
  ALIKI_CLASSES = File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "lib/rdoc/generator/template/aliki/_sidebar_classes.rhtml")

  class Rendering
    def initialize = @classes = %w[Shop]

    def rel_prefix = "../.."

    def generate_class_index_content(classes, prefix) = "<ul>#{classes.join} #{prefix}</ul>"

    def contents(_prefix, _current) = Struct.new(:closes_other_sections?).new(false)

    def page = binding
  end

  # When this fails after an update of RDoc, make Aliki's change in RDoculous's
  # partial too.
  def test_renders_the_list_of_classes_as_aliki_does = assert_equal rendered(ALIKI_CLASSES), rendered("#{RDoculous::Theme::FOLDER}/_sidebar_classes.rhtml")

  def test_declares_the_license_and_copyright_of_aliki_s_list_of_classes_that_it_copies
    header = File.read(File.join(RDoculous::Theme::FOLDER, "_sidebar_classes.rhtml"))[/\A<%#.*?%>/m]

    assert_equal({ "SPDX-FileCopyrightText" => "Stan Lo", "SPDX-License-Identifier" => "MIT" }, header.scan(/^ *(SPDX-[\w-]+): (.+)$/).to_h)
  end

  private def rendered(path) = ERB.new(File.read(path), trim_mode: "-").result(Rendering.new.page).gsub(/>\s+</, "><").strip
end
