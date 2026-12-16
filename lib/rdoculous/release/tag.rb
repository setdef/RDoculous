# frozen_string_literal: true

module RDoculous
  class Release
    class Tag < Data.define(:name)
      PATTERN = /\Av\d+\.\d+\.\d+\z/

      NUMBER = /0|[1-9]\d*/
      PRERELEASE = /#{NUMBER}|\d*[a-zA-Z-][\da-zA-Z-]*/
      BUILD = /[\da-zA-Z-]+/
      SEMVER = /\A#{NUMBER}\.#{NUMBER}\.#{NUMBER}(?:-#{PRERELEASE}(?:\.#{PRERELEASE})*)?(?:\+#{BUILD}(?:\.#{BUILD})*)?\z/

      def self.all(git) = git.run("tag", "--list", "--sort=-version:refname").split("\n").grep(PATTERN).map { new(it) }

      def folder = SiteFolder.new([name.rpartition(".").first])

      def semver = number[SEMVER]

      def gem_version = Gem::Version.new(number).to_s

      private def number = name.delete_prefix("v")
    end
  end
end
