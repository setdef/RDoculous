# frozen_string_literal: true

require "fileutils"
require "tmpdir"

# The record of the sites a test's builds built, in a folder made for that
# test and deleted after it, so that no test writes into the state folder of
# the computer it runs on, and no test reads a record that another wrote.
# Poka-Yoke Mutation forks the processes that run the tests from one that
# loaded them, so a folder made while a file loads would be every process's,
# and a process that read the record while another wrote it would fail its
# test.
module BuiltSitesRecord
  def built_sites = RDoculous::BuiltSites.in(@built_sites_folder ||= Dir.mktmpdir("rdoculous-state-"))

  def after_teardown
    FileUtils.rm_rf(@built_sites_folder) if @built_sites_folder
    super
  end
end
