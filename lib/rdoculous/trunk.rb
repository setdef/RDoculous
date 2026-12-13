# frozen_string_literal: true

module RDoculous
  class Trunk
    include Documented

    attr_reader :sources

    def initialize(git:, sources: Sources::DEFAULT)
      @sources = sources
      @revision = Revision.new(git:, name: "HEAD")
    end

    def folder = "trunk"

    def label = "trunk"

    def listed = @revision.listed

    def read(paths) = @revision.read(paths)

    def semver = nil

    def gem_version = nil
  end
end
