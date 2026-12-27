# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

# RDoc prints its warnings on Ruby's own streams, whatever streams a build has.
class WarningsTest < Minitest::Test
  FILES = {
    ".rdoc_options" => "warn_missing_rdoc_ref: true\n",
    "README.rdoc" => "= Shop\n\nSee rdoc-ref:Nowhere, and {the notes}[Shop/Cart.md].\n",
    "Shop/Cart.md" => "The file of the project's where the class's Markdown file would be.\n",
    "lib/shop.rb" => "class Shop\n  # See rdoc-ref:Nobody.\n  class Cart\n  end\nend\n",
  }.freeze

  WARNINGS = ["Shop/Cart.html: `rdoc-ref:Nobody.` can't be resolved for `Nobody.`", "index.html: `rdoc-ref:Nowhere,` can't be resolved for `Nowhere,`"].freeze

  def setup = @repository = Repository.new.write(FILES)

  def teardown = @repository.delete

  def test_prints_each_warning_once_when_it_writes_a_page_twice_for_want_of_its_markdown_file = assert_equal WARNINGS, warnings("")

  def test_prints_each_warning_once_when_it_writes_the_latest_version_twice = assert_equal WARNINGS, warnings("canonical-root \"https://example.com/\"\n")

  private def warnings(settings)
    @repository.write(RDoculous::SettingsFile::PATH => "check-links #false\n#{settings}").commit
    capture_io { RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder: @repository.root).run(["build"]) }.join.lines(chomp: true).grep(/rdoc-ref/).sort
  end
end
