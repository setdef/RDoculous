# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require_relative "test_helper"

class MergeReportTest < Minitest::Test
  DOCS = RDoculous::FolderMerge.new(names: %w[Docs docs])

  PAGES = RDoculous::FileMerge.new(names: %w[Shop/API.html Shop/Api.html])

  def test_says_nothing_without_a_merge = assert_empty report

  def test_gives_each_pair_of_folders_once_with_the_versions_that_it_is_in
    assert_equal(<<~TEXT, report(found(DOCS, "trunk"), found(DOCS, "v1.2"), found(DOCS, "v1.1")))
      rdoculous: this disk ignores case, so each of these pairs of folders is one folder on it. On a server that tells case apart, as most do, links to one folder of each pair lead nowhere. A build on Linux, as in CI, gives a site that works everywhere:
        Docs/ and docs/, in trunk, v1.2, and v1.1
    TEXT
  end

  def test_says_that_the_site_has_only_one_of_two_files
    assert_equal(<<~TEXT, report(found(PAGES, "trunk"), found(PAGES, "v1.0")))
      rdoculous: this disk ignores case, so each of these pairs of files is one file on it, and the site has only one of the two. On a server that tells case apart, as most do, links to one of each pair lead nowhere. A build on Linux, as in CI, gives a site that works everywhere:
        Shop/API.html and Shop/Api.html, in trunk and v1.0
    TEXT
  end

  def test_gives_the_folders_before_the_files_and_each_in_order
    other = RDoculous::FolderMerge.new(names: %w[Cafe cafe])
    lines = report(found(PAGES, "trunk"), found(DOCS, "trunk"), found(other, "v1.2")).lines(chomp: true)

    assert_equal ["  Cafe/ and cafe/, in v1.2", "  Docs/ and docs/, in trunk"], lines[1, 2]
    assert_equal "  Shop/API.html and Shop/Api.html, in trunk", lines.last
  end

  private def found(merge, label) = RDoculous::MergeLine.new(merge:, labels: [label])

  private def report(*found)
    err = StringIO.new
    RDoculous::MergeReport.new(found:).report_to(RDoculous::Console.new(out: StringIO.new, err:))
    err.string
  end
end
