# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class AmbiguousHtmlTest < Minitest::Test
  AMBIGUOUS = "<frameset><script>1</script></frameset>"

  SELMA = %(ParsingAmbiguity(ParsingAmbiguityError { on_tag_name: "script" }))

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_writes_raw_html_in_a_ruby_comment_as_rdoc_does_and_says_what_it_can_t_do_with_it
    @repository.write("README.md" => "# Shop\n", "lib/a.rb" => "# :markup: markdown\n# Docs.\n#\n# <div>#{AMBIGUOUS}</div>\n#\n# See [the shop](README.md).\nclass A; end\n").commit
    status, said = build

    assert_equal 0, status
    assert_includes File.read(File.join(@repository.root, "tmp/site/trunk/A.html")), %(<div>#{AMBIGUOUS}</div>\n<p>See <a href="index.html">the shop</a>.</p>)
    assert_equal ["rdoculous: building trunk\n", "rdoculous: trunk: leaving the raw HTML on A.html out of the link check, the files to copy, and the page's Markdown file, since a browser could read it in more than one way: #{SELMA}\n"], said.lines.first(2)
  end

  def test_stops_a_build_on_raw_html_in_a_markdown_page_with_the_file_and_the_version
    @repository.write("README.md" => "# Shop\n\n#{AMBIGUOUS}\n").commit

    assert_equal [1, stopped("trunk: README.md")], build
  end

  def test_stops_a_build_on_ambiguity_that_only_the_whole_page_has
    @repository.write("README.md" => "# Shop\n", "doc/guide.md" => "# Guide\n\nA <frameset> b <script>1</script> c\n").commit

    assert_equal [1, stopped("trunk: doc/guide.md")], build
  end

  def test_names_the_file_of_the_page_that_has_the_html_when_another_page_links_to_it
    @repository.write("README.md" => "# Shop\n\nSee [the guide](doc/guide.md#guide).\n", "doc/guide.md" => "# Guide\n\nA <frameset> b <script>1</script> c\n").commit

    assert_equal [1, stopped("trunk: doc/guide.md")], build
  end

  private def stopped(origin) = "rdoculous: building trunk\nrdoculous: #{origin} has HTML that a browser could read in more than one way, so RDoculous can't read it: #{SELMA}\n"

  private def build
    err = StringIO.new
    status = RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root).run(["build"])
    [status, err.string]
  end
end
