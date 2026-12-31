# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

require "stringio"

class ReleasesWithoutDocsTest < Minitest::Test
  # The last release's commit is trunk's too, so trunk has nothing to document.
  # There is a release for each way to have nothing that RDoc writes a page of,
  # and one with code that has no class, which RDoc writes an index of.
  BARE = {
    "v0.1.0" => {},
    "v0.2.0" => { ".gitignore" => "/pkg\n" },
    "v0.3.0" => { "test/shop_test.rb" => "# A test.\n" },
    "v0.4.0" => { "logo.png" => "PNG\x00 of the logo.\n" },
    "v0.5.0" => { "shop.gemspec" => "Gem::Specification.new\n" },
    "v0.6.0" => { "examples/cart.rb" => "class Cart\nend\n" },
    "v0.7.0" => { "sig/shop.rbs" => "class Shop < \n" },
  }.freeze

  WITH_DOCS = { "v1.0.0" => { "shop.rb" => "puts 1\n" }, "v1.1.0" => {} }.freeze

  # The settings keep the classes of the examples out of the API reference.
  SETTINGS = { ".config/rdoculous/config.kdl" => %(section "Examples" path="examples/**" reference=#false\n) }.freeze

  def self.repository = @repository ||= BARE.merge(WITH_DOCS).reduce(Repository.new) { |repository, (tag, files)| release(repository, tag, files) }.write(SETTINGS)

  def self.release(repository, tag, files)
    (Dir.children(repository.root) - [".git"]).each { FileUtils.rm_rf(File.join(repository.root, it)) }
    repository.write(files).commit(tag:)
  end

  Minitest.after_run { @repository&.delete }

  def test_has_no_release_in_which_rdoc_has_nothing_to_write = assert_equal %w[v1.0.0], project.versions.map(&:label)

  def test_s_latest_is_the_highest_release_with_docs = assert_equal ["v1.0.0", "v1.0"], project.latest.then { [it.label, it.folder.path] }

  def test_says_which_releases_it_leaves_out_and_why = assert_equal ["trunk, which has nothing to document", *%w[v1.1.0 v0.7.0 v0.6.0 v0.5.0 v0.4.0 v0.3.0 v0.2.0 v0.1.0].map { "#{it}, whose commit has nothing to document" }], project.left_out

  def test_leads_to_no_release_without_docs_from_the_front_page = Dir.mktmpdir do |output|
    messages = StringIO.new
    status = RDoculous::CommandLine.new(out: StringIO.new, err: messages, folder: self.class.repository.root).run(["build", "--output", File.join(output, "site")])

    assert_equal 0, status, messages.string
    assert_includes messages.string, "rdoculous: leaving out v0.1.0, whose commit has nothing to document\n"
    assert_equal %w[v1.0/index.html], File.read(File.join(output, "site/index.html")).scan(%r{href="((?:trunk|v[\d.]+)/index\.html)"}).flatten.uniq.sort
  end

  private def project = RDoculous::Project.of(RDoculous::Checkout.at(self.class.repository.root, output: "doc"))
end
