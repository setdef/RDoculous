# frozen_string_literal: true

module RDoculous
  class Release
    include Documented

    TAG = /\Av\d+\.\d+\.\d+\z/

    def self.all(git, sources: Sources::DEFAULT) = tags(git).map { new(git:, tag: it, sources:) }.uniq(&:folder)

    def self.tags(git) = git.run("tag", "--list", "--sort=-version:refname").split("\n").grep(TAG)

    attr_reader :label, :sources

    def initialize(git:, tag:, sources: Sources::DEFAULT)
      @git = git
      @label = tag
      @sources = sources
    end

    def folder = label.rpartition(".").first

    def listed = revision.listed

    def read(paths) = revision.read(paths)

    private def revision = Revision.new(git: @git, name: "refs/tags/#{label}")
  end
end
