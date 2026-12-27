# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

class GitTest < Minitest::Test
  EMPTY_BLOB = "e69de29bb2d1d6434b8b29ae775ad8c2e48c5391"

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_reads_blobs_in_the_order_asked_whatever_their_sizes
    texts = ["# Shop\n\nA shop.\n", "", "two\nlines\n", "\x00\xFF binary".b]
    ids = texts.map { @repository.git("hash-object", "-w", "--stdin", input: it).chomp }

    assert_equal texts.map(&:b), git.blobs(ids.reverse).reverse
  end

  # Windows refuses a file name with a line break, so this one goes into Git's
  # index alone. Git for Windows refuses it there too, unless core.protectNTFS
  # is off.
  def test_lists_what_git_separates_with_nul_bytes
    @repository.write("a b.md" => "").git("add", "a b.md")
    @repository.git("-c", "core.protectNTFS=false", "update-index", "--add", "--cacheinfo", "100644,#{EMPTY_BLOB},c\nd.md")

    assert_equal ["a b.md", "c\nd.md"], git.list(%w[ls-files -z])
  end

  def test_gives_git_an_empty_standard_input = assert_equal "#{EMPTY_BLOB}\n", git.run("hash-object", "--stdin")

  def test_runs_git_in_the_c_locale_whatever_the_locale_of_the_computer
    locale = ENV.fetch("LC_ALL", nil)
    ENV["LC_ALL"] = "de_DE.UTF-8"

    assert_equal "C", git.run("-c", %(alias.locale=!printf %s "$LC_ALL"), "locale")
  ensure
    ENV["LC_ALL"] = locale
  end

  def test_gives_the_top_of_its_repository_and_its_folder_s_place_below_it
    @repository.write("gems/thé/README.md" => "# Tea\n")
    folder = RDoculous::Git.new(File.join(@repository.root, "gems/thé"))

    assert_equal [@repository.root, "gems/thé/"], [folder.top, folder.prefix]
    assert_equal "", git.prefix
  end

  def test_runs_in_its_folder = assert_equal "#{@repository.root}\n", git.run("rev-parse", "--show-toplevel")

  def test_raises_what_git_said_when_it_fails
    error = assert_raises(RDoculous::Error) { git.run("show", "refs/tags/v9.9.9") }

    assert_match(/\Agit show failed in #{Regexp.escape(@repository.root)}: fatal: .*v9\.9\.9/, error.message)
    assert_equal error.message.strip, error.message
  end

  def test_says_git_isn_t_on_path_when_it_can_t_start = assert_equal "rdoculous-missing-git isn't on PATH", assert_raises(RDoculous::Git::Unavailable) { RDoculous::Git.new(@repository.root, program: "rdoculous-missing-git").run("status") }.message

  def test_says_no_repository_holds_a_folder_outside_every_repository = Dir.mktmpdir do |folder|
    assert_equal "no git repository holds it", assert_raises(RDoculous::Git::Unavailable) { RDoculous::Git.new(folder).run("rev-parse", "--show-toplevel") }.message
  end

  def test_says_what_went_wrong_in_a_repository_without_a_commit = assert_match(/\Agit ls-tree failed in /, assert_raises(RDoculous::Error) { git.run("ls-tree", "HEAD") }.tap { refute_kind_of RDoculous::Git::Unavailable, it }.message)

  private def git = RDoculous::Git.new(@repository.root)
end
