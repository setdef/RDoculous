# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "test_helper"

class SiteListingTest < Minitest::Test
  def setup
    @site = Dir.mktmpdir("rdoculous-site-listing-test-")
    FileUtils.mkdir_p(File.join(@site, "trunk", "css"))
    File.write(File.join(@site, "index.html"), "The site.")
    File.write(File.join(@site, "trunk", "css", "rdoc.css"), "body {}")
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_is_the_same_for_a_site_that_nobody_touched = assert_equal digest, digest

  def test_changes_when_someone_adds_a_file = assert_changes { File.write(File.join(@site, "CNAME"), "docs.example.com") }

  def test_changes_when_someone_adds_a_hidden_file = assert_changes { File.write(File.join(@site, "trunk", ".keep"), "") }

  def test_changes_when_someone_adds_a_folder = assert_changes { Dir.mkdir(File.join(@site, "drafts")) }

  def test_changes_when_someone_renames_a_file = assert_changes { File.rename(File.join(@site, "index.html"), File.join(@site, "home.html")) }

  def test_changes_when_a_file_changes_size = assert_changes { File.write(File.join(@site, "index.html"), "Another site.") }

  def test_changes_when_a_file_changes_time = assert_changes { File.utime(Time.at(0), Time.at(0), File.join(@site, "index.html")) }

  def test_is_the_same_when_only_a_folder_s_time_changes
    before = digest
    File.utime(Time.at(0), Time.at(0), File.join(@site, "trunk", "css"))

    assert_equal before, digest
  end

  def test_changes_when_a_folder_becomes_a_file_of_the_same_name = assert_changes do
    FileUtils.rm_rf(File.join(@site, "trunk", "css"))
    File.write(File.join(@site, "trunk", "css"), "")
  end

  def test_is_recorded_as_its_folder_s_real_path_and_its_digest = assert_equal(
    { File.join(File.realpath(@site), "trunk").b => RDoculous::SiteListing.new(File.join(@site, "trunk")).digest },
    RDoculous::SiteListing.new(File.join(@site, "trunk", "css", "..")).to_h
  )

  private def assert_changes
    before = digest
    yield

    refute_equal before, digest
  end

  private def digest = RDoculous::SiteListing.new(@site).digest
end
