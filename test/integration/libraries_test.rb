# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require_relative "../test_helper"

class LibrariesTest < Minitest::Test
  def setup = @site = Dir.mktmpdir("rdoculous-libraries-test-")

  def teardown = FileUtils.rm_rf(@site)

  def test_copies_each_file_of_its_folder_into_the_libraries_folder_of_the_site
    RDoculous::Libraries.new.write(@site)

    refute_empty files
    files.each { assert FileUtils.compare_file(File.join(RDoculous::Libraries::SOURCE, it), File.join(@site, "libraries", it)), it }
  end

  def test_names_the_folder_libraries_whatever_the_folder_it_copies_is_named
    Dir.mktmpdir("rdoculous-scripts-test-") do |scripts|
      File.write(File.join(scripts, "one.js"), "1")
      RDoculous::Libraries.new(source: scripts).write(@site)
    end

    assert_equal ["libraries"], Dir.children(@site)
    assert_equal ["one.js"], Dir.children(File.join(@site, "libraries"))
  end

  def test_has_the_files_that_rdoculous_s_script_loads = %w[mathjax/tex-svg-nofont.js mathjax/a11y/assistive-mml.js mathjax/mathjax-tex-font/svg.js mermaid/mermaid.esm.min.mjs].each { assert_includes files, it }

  def test_holds_beside_each_library_the_licenses_of_the_packages_it_bundles = %w[mathjax/licenses/mathjax/LICENSE mathjax/licenses/mathjax-tex-font/LICENSE mermaid/licenses/mermaid/LICENSE mermaid/licenses/dompurify/LICENSE].each { assert_includes files, it }

  def test_leaves_out_the_elk_layout_of_mermaid_whose_license_is_not_permissive = assert_empty files.grep(/elk/i)

  def test_leaves_out_mathjax_s_new_computer_modern_font_whose_licenses_are_not_permissive = assert_empty(files.select { File.read(File.join(RDoculous::Libraries::SOURCE, it)).include?("MathJaxNewcm") })

  private def files = Dir.glob("**/*", base: RDoculous::Libraries::SOURCE).select { File.file?(File.join(RDoculous::Libraries::SOURCE, it)) }
end
