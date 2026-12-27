# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

# On a disk that ignores case, Docs/Index.html and docs/index.html are one file.
class FolderIndexBesideAClassTest < Minitest::Test
  FILES = {
    "README.md" => "# Shop\n\nRead [the docs](docs/), or [the parts](docs).\n",
    "docs/guide.md" => "# How to shop\n",
    "docs/api/index.md" => "# The interface\n",
    "lib/docs.rb" => "module Docs\n  # Finds a page.\n  class Index\n  end\n\n  module API\n    # Finds a call.\n    class Index\n    end\n  end\nend\n",
  }.freeze

  def setup
    @repository = Repository.new.write(FILES).commit

    assert_equal 0, RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder: @repository.root).run(["build"])
  end

  def teardown = @repository.delete

  def test_has_the_page_of_the_class_where_rdoc_has_it = assert_equal ["Finds a page.", "Finds a call."], %w[Docs/Index.html Docs/API/Index.html].map { read(it)[%r{<section class="description">.*?<p>(.*?)</p>}m, 1] }

  def test_has_the_index_of_the_folder_beside_it = assert_equal [["guide_md.html", "How to shop"], ["api/index.folder.html", "api/"]], entries("docs/index.folder.html")

  def test_has_the_markdown_file_of_each = assert_equal ["# class Docs::Index", "# docs"], %w[Docs/Index.md docs/index.folder.md].map { read(it)[/^# .*/] }

  def test_leads_a_link_to_the_folder_to_its_index = assert_equal %w[docs/index.folder.html docs/index.folder.html], read("index.html").scan(%r{<a href="([^"]*)">the (?:docs|parts)</a>}).flatten

  private def entries(page) = read(page)[%r{<main.*?</main>}m].scan(%r{<li><a href="([^"]+)">(.*?)</a></li>})

  private def read(path) = File.read(File.join(@repository.root, "tmp/site/trunk", path))
end
