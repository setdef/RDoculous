# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Release
    include Documented

    attr_reader :revision, :sources, :folder

    def initialize(revision:, tag:, folder:, sources: Sources::DEFAULT)
      @revision = revision
      @tag = tag
      @sources = sources
      @folder = folder
    end

    def label = @tag.label

    def released? = true

    def semver = @tag.semver

    def gem_version = @tag.gem_version

    def prerelease? = @tag.prerelease?
  end
end
