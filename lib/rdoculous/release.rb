# frozen_string_literal: true

module RDoculous
  class Release
    include Documented

    attr_reader :sources, :folder

    def initialize(git:, tag:, sources: Sources::DEFAULT, folder: tag.folder)
      @tag = tag
      @sources = sources
      @folder = folder
      @revision = Revision.new(git:, name: "refs/tags/#{label}")
    end

    def label = @tag.name

    def listed = @revision.listed

    def read(paths) = @revision.read(paths)

    def semver = @tag.semver

    def gem_version = @tag.gem_version

    def prerelease? = @tag.prerelease?
  end
end
