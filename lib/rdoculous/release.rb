# frozen_string_literal: true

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

    def label = @tag.name

    def released? = true

    def semver = @tag.semver

    def gem_version = @tag.gem_version

    def prerelease? = @tag.prerelease?
  end
end
