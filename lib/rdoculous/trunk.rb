# frozen_string_literal: true

module RDoculous
  class Trunk
    include Documented

    FOLDER = SiteFolder.new(["trunk"])

    attr_reader :sources, :folder

    def initialize(revision:, sources: Sources::DEFAULT, folder: FOLDER)
      @revision = revision
      @sources = sources
      @folder = folder
    end

    def label = "trunk"

    def listed = @revision.listed

    def read(paths) = @revision.read(paths)

    def semver = nil

    def gem_version = nil
  end
end
