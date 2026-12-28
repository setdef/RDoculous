# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A version of a project without a repository or a folder, for the tests that
# render one. With +others+, RDoc chooses the +files+ alone.
class VersionInMemory
  include RDoculous::Documented

  attr_reader :label, :folder, :sources, :hosting, :surroundings

  def initialize(label, folder, files, others: {}, sources: RDoculous::Sources::DEFAULT, hosting: RDoculous::NoHosting::NONE, surroundings: RDoculous::Surroundings::NONE)
    @label = label
    @folder = folder
    @contents = others.empty? ? files : { ".document" => files.keys.join("\n"), **files, **others }
    @sources = sources
    @hosting = hosting
    @surroundings = surroundings
  end

  def listed = @contents.keys

  def read(paths) = @contents.slice(*paths)

  def doubtful = RDoculous::NoFile

  def rdoc_options = RDoculous::RDocOptions.new("")

  # Only trunk's build prints counts.
  def released? = true

  def semver = nil

  def gem_version = nil
end
