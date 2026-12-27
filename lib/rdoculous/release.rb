# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Release
    include AtRevision
    include Documented

    attr_reader :revision, :sources, :folder

    def initialize(revision:, tag:, folder:, sources: Sources::DEFAULT)
      @revision = revision
      @tag = tag
      @sources = sources
      @folder = folder
    end

    # Nobody can change the options in a release.
    def rdoc_options = @rdoc_options ||= super.or_defaults

    def label = @tag.label

    def released? = true

    # Parsing is much of a build, and RDoc parses every page, so only a release
    # whose files have none is parsed ahead.
    def any_docs? = @any_docs ||= pages_first.any? { Sources.page?(it) || Trial.of(self, it).documents? }

    private def pages_first = chosen_paths.partition { Sources.page?(it) }.flatten

    private def chosen_paths = chosen.among(listed)

    def semver = @tag.semver

    def gem_version = @tag.gem_version

    def prerelease? = @tag.prerelease?
  end
end
