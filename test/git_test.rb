# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/repository"

class GitTest < Minitest::Test
  EMPTY_BLOB = "e69de29bb2d1d6434b8b29ae775ad8c2e48c5391"

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_reads_blobs_in_the_order_asked_whatever_their_sizes
    texts = ["# Shop\n\nA shop.\n", "", "two\nlines\n", "\x00\xFF binary".b]
    ids = texts.map { @repository.git("hash-object", "-w", "--stdin", input: it).chomp }

    assert_equal texts.map(&:b), git.blobs(ids.reverse).reverse
  end

  # Windows refuses a file name with a line break in it, and so does Git for
  # Windows unless core.protectNTFS is off, so that name goes into git's index
  # without a file on disk.
  def test_lists_what_git_separates_with_nul_bytes
    @repository.write("a b.md" => "").git("add", "a b.md")
    @repository.git("-c", "core.protectNTFS=false", "update-index", "--add", "--cacheinfo", "100644,#{EMPTY_BLOB},c\nd.md")

    assert_equal ["a b.md", "c\nd.md"], git.list(%w[ls-files -z])
  end

  def test_gives_git_an_empty_standard_input = assert_equal "#{EMPTY_BLOB}\n", git.run("hash-object", "--stdin")

  def test_runs_in_its_folder = assert_equal "#{@repository.root}\n", git.run("rev-parse", "--show-toplevel")

  def test_raises_what_git_said_when_it_fails
    error = assert_raises(RDoculous::Error) { git.run("show", "refs/tags/v9.9.9") }

    assert_match(/\Agit show failed in #{Regexp.escape(@repository.root)}: fatal: .*v9\.9\.9/, error.message)
    assert_equal error.message.strip, error.message
  end

  private def git = RDoculous::Git.new(@repository.root)
end
