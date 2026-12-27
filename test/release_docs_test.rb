# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

# Parsing is much of a build, so the name of a page answers without it.
class ReleaseDocsTest < Minitest::Test
  # A tag's files by name alone, so that reading one fails the test.
  Named = Data.define(:listed, :chosen) do
    def rdoc_options = RDoculous::RDocOptions.new("")

    def doubtful = RDoculous::NoFile

    def documented(_options) = chosen

    def read(_paths) = raise("read a file")
  end

  def test_knows_from_its_readme_alone_that_it_has_docs = assert_predicate release(%w[README.md lib/shop.rb], chosen: %w[lib/shop.rb]), :any_docs?

  def test_knows_from_a_page_that_rdoc_chooses_that_it_has_docs = assert_predicate release(%w[lib/shop.rb docs/guide.rdoc], chosen: %w[docs/guide.rdoc]), :any_docs?

  def test_has_none_without_a_file_to_build_them_from = refute_predicate release(%w[logo.png], chosen: []), :any_docs?

  # A tag's files that can be read, each as an empty file.
  class Readable < Named
    def read(paths) = paths.to_h { [it, ""] }
  end

  # A setting that excludes nothing, and records what it was asked about.
  Recording = Data.define(:asked) do
    def covers?(path)
      asked << path
      false
    end
  end

  def test_chooses_its_files_once_whoever_asks_first
    asked = []
    release = release(%w[README.md lib/shop.rb], chosen: %w[README.md lib/shop.rb], revision: Readable, excluded: [Recording.new(asked)])

    assert_predicate release, :any_docs?
    2.times { assert_equal %w[README.md lib/shop.rb], release.files.keys }
    assert_equal %w[README.md lib/shop.rb], asked
  end

  private def release(listed, chosen:, revision: Named, excluded: []) = RDoculous::Release.new(revision: revision.new(listed, chosen), tag: RDoculous::Release::Tag.new("v1.0.0", "1.0.0"), folder: RDoculous::SiteFolder.new(["v1.0"]), sources: RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded:))
end
