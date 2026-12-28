# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/rdoc_choice"

class FolderCheckoutTest < Minitest::Test
  FILES = {
    "README.md" => "# Shop\n",
    "Gemfile" => "source \"https://rubygems.org\"\n",
    "lib/shop.rb" => "module Shop\nend\n",
    "notes.yml" => "a: 1\n",
    "shop.gemspec" => "Gem::Specification.new\n",
    "test/shop_test.rb" => "class ShopTest\nend\n",
    ".hidden.md" => "# Hidden\n",
  }.freeze

  def setup = @root = RDoculous::RealFolder.of(Dir.mktmpdir("rdoculous-folder-")).path

  def teardown = FileUtils.rm_rf(@root)

  def test_documents_the_files_rdoc_chooses = assert_equal(%w[Gemfile README.md lib/shop.rb], documented(FILES))

  def test_documents_what_a_document_file_lists = assert_equal(%w[lib/shop.rb], documented({ **FILES, ".document" => "lib\n" }))

  def test_documents_a_hidden_file_that_a_document_file_lists = assert_equal(%w[.github/notes.md .hidden.md], documented({ **FILES, ".github/notes.md" => "# Notes\n", ".document" => ".hidden.md .github\n" }))

  def test_leaves_out_what_the_rdoc_options_exclude = assert_equal(%w[README.md lib/shop.rb], documented({ **FILES, ".rdoc_options" => "exclude:\n- Gemfile\n" }))

  def test_documents_what_the_default_exclude_covers_when_the_rdoc_options_turn_it_off = assert_includes documented({ **FILES, ".rdoc_options" => "apply_default_exclude: false\n" }), "shop.gemspec"

  def test_has_the_options_of_the_file_in_the_folder_or_none
    before = checkout.head.rdoc_options.title
    write(".rdoc_options" => "title: Tea\n")

    assert_equal [nil, "Tea"], [before, checkout.head.rdoc_options.title]
  end

  def test_stops_on_rdoc_options_that_rdoc_can_t_read
    write(".rdoc_options" => "--- !ruby/object:Object {}\n")

    assert_equal "RDoc can't read .rdoc_options: Tried to load unspecified class: Object", assert_raises(RDoculous::Error) { chosen(checkout) }.message
  end

  def test_lists_every_file_hidden_or_not
    write(FILES.merge(".github/notes.md" => "# Notes\n", "lib/.keep" => "", "lib/.gitignore" => "tmp\n"))

    assert_equal %w[.github/notes.md .hidden.md Gemfile README.md lib/.gitignore lib/.keep lib/shop.rb notes.yml shop.gemspec test/shop_test.rb], checkout.head.listed.sort
  end

  # Git lists neither, and a remote's address in .git/config can hold a password.
  def test_lists_nothing_that_git_keeps_of_a_repository
    write(FILES.slice("README.md").merge(".git/config" => "", "vendor/cup/.git" => "gitdir: ../cup\n", "vendor/tea/.git/notes.md" => "# Notes\n"))

    assert_equal %w[README.md], checkout.head.listed
  end

  def test_lists_and_documents_nothing_in_the_output_folder
    write(FILES.slice("README.md").merge("tmp/site/index.html" => "<p>Site</p>\n", "tmp/site/notes.md" => "# Notes\n"))
    checkout = checkout(output: File.join(@root, "tmp/site"))

    assert_equal [%w[README.md], %w[README.md]], [checkout.head.listed, chosen(checkout)]
  end

  def test_lists_a_symbolic_link_to_a_file_inside_the_folder
    write(FILES.slice("README.md"))
    File.symlink("README.md", File.join(@root, "INDEX.md"))

    assert_equal({ "INDEX.md" => "# Shop\n", "README.md" => "# Shop\n" }, checkout.head.read(checkout.head.listed))
  end

  def test_leaves_out_a_symbolic_link_that_doesn_t_have_the_hidden_names_of_the_file_that_it_leads_to
    write(".env" => "TOKEN=1\n", ".keys/token" => "1\n", "README.md" => "# Shop\n")
    { "settings.txt" => ".env", "token.txt" => ".keys/token", ".settings" => ".env", ".keys/env" => "../.env", ".keys/copy" => "token", ".readme" => "README.md" }.each { |link, file| File.symlink(file, File.join(@root, link)) }

    assert_equal %w[.env .keys/copy .keys/token README.md], checkout.head.listed.sort
  end

  def test_leaves_out_a_symbolic_link_to_a_file_outside_the_folder
    write(FILES.slice("README.md"))
    File.symlink(__FILE__, File.join(@root, "secret.rb"))

    assert_equal [%w[README.md], %w[README.md]], [checkout.head.listed, chosen(checkout)]
  end

  def test_reads_only_the_files_it_lists
    write(FILES)

    assert_equal({ ".hidden.md" => "# Hidden\n", "notes.yml" => "a: 1\n" }, checkout.head.read(%w[notes.yml .hidden.md missing.md ../secret.md]))
  end

  def test_is_at_the_real_path_of_its_folder = assert_equal @root, RDoculous::FolderCheckout.new(root: "#{@root}/.", output: "doc", reason: "").root

  def test_has_no_releases = checkout.releases(RDoculous::Sources::DEFAULT, RDoculous::LatestFolder::FOLDER, RDoculous::Selection.new(series: RDoculous::Series.new(RDoculous::MinorVersion), tags: RDoculous::ReleaseTags::DEFAULT, oldest: RDoculous::NoOldestVersion::NONE)).then { assert_equal [[], nil, []], [it.to_a, it.latest, it.left_out] }

  def test_says_where_it_reads_the_files_and_why
    err = StringIO.new
    checkout.announce(RDoculous::Console.new(out: StringIO.new, err:))

    assert_equal "rdoculous: reading the files in #{@root}, since git isn't on PATH\n", err.string
  end

  def test_has_nothing_around_it = assert_same RDoculous::Surroundings::NONE, checkout.head.surroundings

  def test_has_no_address_of_its_files = assert_nil checkout.head.hosting.file("README.md")

  def test_names_the_folder_where_a_file_must_be = assert_equal "the project's folder", checkout.head.place

  private def checkout(output: File.join(@root, "tmp/site")) = RDoculous::FolderCheckout.new(root: @root, output:, reason: "git isn't on PATH")

  private def chosen(checkout) = RDocChoice.in(RDoculous::Trunk.new(revision: checkout.head))

  private def documented(files)
    write(files)
    chosen(checkout)
  end

  private def write(files)
    files.each do |path, text|
      file = File.join(@root, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, text)
    end
  end
end
