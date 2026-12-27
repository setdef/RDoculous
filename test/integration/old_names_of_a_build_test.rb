# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class OldNamesOfABuildTest < Minitest::Test
  # An output folder where a folder kept its old name. Ruby can't undo a prepend,
  # so #let_go ends its effect.
  class OldName < Module
    KEPT = RDoculous::OldNames.new(changes: [RDoculous::NameChange.new(folder: "/site", old: "trunk/Docs", new: "trunk/docs")])

    def initialize
      super
      @there = true
      shape = self
      define_method(:write) { |&block| super(&block).then { shape.there? ? KEPT : it } }
    end

    def there? = @there

    def let_go = @there = false
  end

  def setup
    @repository = Repository.new.write("README.md" => "# Shop\n").commit
    @old_name = OldName.new.tap { RDoculous::OutputFolder.prepend(it) }
  end

  def teardown
    @old_name.let_go
    @repository.delete
  end

  def test_says_which_folder_kept_its_old_name_and_finishes
    err = StringIO.new

    assert_equal 0, RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root).run(["build"])
    assert_match(%r{^rdoculous: each of these folders kept its old name, .*:\n  /site/trunk/Docs, which is docs in the links\nrdoculous: wrote the site to }, err.string)
    assert_path_exists File.join(@repository.root, "tmp/site/trunk/index.html")
  end
end
