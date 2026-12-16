# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "test_helper"

class BuiltSitesTest < Minitest::Test
  def setup
    @parent = File.realpath(Dir.mktmpdir("rdoculous-built-sites-test-"))
    @sites = RDoculous::BuiltSites.in(File.join(@parent, "state"))
  end

  def teardown = FileUtils.rm_rf(@parent)

  def test_vouches_for_no_folder_before_its_first_site = refute @sites.built?(site("public"))

  def test_vouches_for_a_site_it_recorded = assert recorded("public").built?(site("public"))

  def test_vouches_for_what_another_build_recorded
    recorded("public")

    assert RDoculous::BuiltSites.in(File.join(@parent, "state")).built?(site("public"))
  end

  def test_vouches_for_each_path_s_site = assert recorded("public", "docs").built?(site("public"))

  def test_vouches_for_no_site_that_someone_added_a_file_to
    recorded("public")
    File.write(File.join(@parent, "public", "CNAME"), "docs.example.com")

    refute @sites.built?(site("public"))
  end

  def test_vouches_for_a_folder_that_an_older_rdoculous_marked
    File.write(File.join(site("public"), ".rdoculous-site"), "RDoculous wrote this folder, and replaces all of it on its next build.\n")

    assert @sites.built?(site("public"))
  end

  def test_keeps_one_entry_for_each_path
    recorded("public")
    File.write(File.join(@parent, "public", "index.html"), "The next site.")
    recorded("public")

    assert_equal 1, RDoculous::RecordFile.new(File.join(@parent, "state", "built-sites")).read.size
  end

  def test_says_it_wrote_the_site_but_couldn_t_record_it
    File.write(File.join(@parent, "state"), "")
    error = assert_raises(RDoculous::Error) { @sites.record(site("public")) }

    assert error.message.start_with?("wrote the site to #{site('public')}, but couldn't record it, so the next build refuses it: #{File.join(@parent, 'state', 'built-sites')}: "), error.message
  end

  def test_says_where_it_couldn_t_read_its_record
    FileUtils.mkdir_p(File.join(@parent, "state", "built-sites"))
    error = assert_raises(RDoculous::Error) { @sites.built?(site("public")) }

    assert error.message.start_with?("#{File.join(@parent, 'state', 'built-sites')}: "), error.message
  end

  private def recorded(*names) = @sites.tap { |sites| names.each { sites.record(site(it)) } }

  private def site(name) = File.join(@parent, name).tap { FileUtils.mkdir_p(it) }
end
