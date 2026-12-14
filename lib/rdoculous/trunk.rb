# frozen_string_literal: true

module RDoculous
  class Trunk
    include Documented

    FOLDER = SiteFolder.new(["trunk"])

    attr_reader :sources, :folder

    def initialize(git:, sources: Sources::DEFAULT, folder: FOLDER)
      @sources = sources
      @folder = folder
      @revision = Revision.new(git:, name: "HEAD")
    end

    def label = "trunk"

    def listed = @revision.listed

    def read(paths) = @revision.read(paths)

    def semver = nil

    def gem_version = nil
  end
end
