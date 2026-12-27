# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A version of a project without a repository or a folder, for the tests that
# render one. RDoc chooses each of +files+, and none of +others+.
class VersionInMemory
  include RDoculous::Documented

  attr_reader :label, :folder, :sources, :hosting, :documented

  def initialize(label, folder, files, others: {}, sources: RDoculous::Sources::DEFAULT, hosting: RDoculous::NoHosting::NONE)
    @label = label
    @folder = folder
    @documented = files
    @contents = files.merge(others)
    @sources = sources
    @hosting = hosting
  end

  def listed = @contents.keys

  def read(paths) = @contents.slice(*paths)

  def doubtful = RDoculous::NoFile

  def surroundings = RDoculous::Surroundings::NONE

  def rdoc_options = RDoculous::RDocOptions.new("")

  # Only trunk's build prints counts.
  def released? = true

  def semver = nil

  def gem_version = nil
end
