# frozen_string_literal: true

module RDoculous
  class Release
    include Documented

    attr_reader :sources, :folder

    def initialize(revision:, tag:, sources: Sources::DEFAULT, folder: tag.folder)
      @revision = revision
      @tag = tag
      @sources = sources
      @folder = folder
    end

    def label = @tag.name

    def listed = @revision.listed

    def read(paths) = @revision.read(paths)

    def semver = @tag.semver

    def gem_version = @tag.gem_version

    def prerelease? = @tag.prerelease?
  end
end
