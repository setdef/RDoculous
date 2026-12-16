# frozen_string_literal: true

module RDoculous
  class Release
    class Tag < Data.define(:name)
      include Comparable

      NUMBER = /0|[1-9]\d*/
      PRERELEASE = /#{NUMBER}|\d*[a-zA-Z-][\da-zA-Z-]*/
      BUILD = /[\da-zA-Z-]+/
      SEMVER = /\A#{NUMBER}\.#{NUMBER}\.#{NUMBER}(?:-#{PRERELEASE}(?:\.#{PRERELEASE})*)?(?:\+#{BUILD}(?:\.#{BUILD})*)?\z/

      def self.all(git) = names(git).map { new(it) }.reject(&:prerelease?)

      # RubyGems reads an empty string as the version 0, so git lists only
      # the tags of v and at least one more character.
      def self.names(git) = git.run("tag", "--list", "v?*").split("\n").select { Gem::Version.correct?(it.delete_prefix("v")) }

      def version = Gem::Version.new(number)

      def prerelease? = version.prerelease?

      def minor = MinorVersion.of(version)

      def folder = minor.folder

      def <=>(other) = [version, name] <=> [other.version, other.name]

      def semver = number[SEMVER]

      def gem_version = version.to_s

      private def number = name.delete_prefix("v")
    end
  end
end
