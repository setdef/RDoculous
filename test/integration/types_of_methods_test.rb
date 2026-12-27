# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class TypesOfMethodsTest < Minitest::Test
  FILES = {
    "lib/shop.rb" => "# The shop.\nclass Shop\n  # Opens it.\n  def open(at) = at\nend\n",
    "sig/shop.rbs" => "class Shop\n  # From the signature.\n  def open: (Integer at) -> Integer\nend\n\nclass Till\n  def count: () -> Integer\nend\n",
  }.freeze

  TYPES = "<code>(Integer at) &rarr; Integer</code>"

  def setup = @repository = Repository.new.write(FILES)

  def teardown = @repository.delete

  def test_keeps_the_types_of_methods_whose_signature_the_settings_exclude
    build("exclude \"sig\"\n")

    assert_equal [TYPES], types
    refute_includes page("Shop.html"), "From the signature."
  end

  def test_keeps_the_types_of_methods_whose_signature_a_document_file_doesn_t_list = Dir.mktmpdir do |folder|
    { **FILES, ".document" => "lib\n" }.each { |path, text| File.join(folder, path).then { FileUtils.mkdir_p(File.dirname(it)) && File.write(it, text) } }
    build_in(folder)

    assert_equal [TYPES], types(folder)
    refute_path_exists path("Till.html", folder)
  end

  def test_has_no_page_that_an_excluded_signature_alone_makes
    build("exclude \"sig\"\n")

    refute_path_exists path("Till.html")
  end

  def test_has_the_page_and_the_text_of_a_signature_that_the_settings_don_t_exclude
    build("")

    assert_path_exists path("Till.html")
    assert_includes page("Shop.html"), "From the signature."
  end

  private def build(settings)
    @repository.write(RDoculous::SettingsFile::PATH => settings).commit

    build_in(@repository.root)
  end

  private def build_in(folder) = assert_equal(0, RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder:).run(["build"]))

  private def types(folder = @repository.root) = page("Shop.html", folder).scan(%r{<pre class="method-type-signature">(<code>.*?</code>)</pre>}).flatten

  private def page(name, folder = @repository.root) = File.read(path(name, folder))

  private def path(name, folder = @repository.root) = File.join(folder, "tmp/site/trunk", name)
end
