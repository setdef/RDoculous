# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Trunk
    include AtRevision
    include Documented
    include AnyDocs

    FOLDER = SiteFolder.new(["trunk"])

    attr_reader :revision, :sources, :folder

    def initialize(revision:, sources: Sources::DEFAULT, folder: FOLDER)
      @revision = revision
      @sources = sources
      @folder = folder
    end

    def label = "trunk"

    def released? = false

    def semver = nil

    def gem_version = nil
  end
end
