# frozen_string_literal: true

module RDoculous
  class Trunk
    include Documented

    attr_reader :sources

    def initialize(git:, sources: Sources::DEFAULT)
      @git = git
      @sources = sources
    end

    def folder = "trunk"

    def label = "trunk"

    def listed = revision.listed

    def read(paths) = revision.read(paths)

    private def revision = Revision.new(git: @git, name: "HEAD")
  end
end
