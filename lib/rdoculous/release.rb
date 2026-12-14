# frozen_string_literal: true

module RDoculous
  class Release
    include Documented

    TAG = /\Av\d+\.\d+\.\d+\z/

    NUMBER = /0|[1-9]\d*/
    PRERELEASE = /#{NUMBER}|\d*[a-zA-Z-][\da-zA-Z-]*/
    BUILD = /[\da-zA-Z-]+/
    SEMVER = /\A#{NUMBER}\.#{NUMBER}\.#{NUMBER}(?:-#{PRERELEASE}(?:\.#{PRERELEASE})*)?(?:\+#{BUILD}(?:\.#{BUILD})*)?\z/

    def self.all(git, sources: Sources::DEFAULT) = tags(git).map { new(git:, tag: it, sources:) }.uniq(&:folder)

    def self.tags(git) = git.run("tag", "--list", "--sort=-version:refname").split("\n").grep(TAG)

    attr_reader :label, :sources

    def initialize(git:, tag:, sources: Sources::DEFAULT)
      @label = tag
      @sources = sources
      @revision = Revision.new(git:, name: "refs/tags/#{label}")
    end

    def folder = SiteFolder.new([label.rpartition(".").first])

    def listed = @revision.listed

    def read(paths) = @revision.read(paths)

    def semver = number[SEMVER]

    def gem_version = Gem::Version.new(number).to_s

    private def number = label.delete_prefix("v")
  end
end
