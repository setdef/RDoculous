# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Release
    class Tag < Data.define(:name)
      NUMBER = /0|[1-9]\d*/
      PRERELEASE = /#{NUMBER}|\d*[a-zA-Z-][\da-zA-Z-]*/
      BUILD = /[\da-zA-Z-]+/
      SEMVER = /\A#{NUMBER}\.#{NUMBER}\.#{NUMBER}(?:-#{PRERELEASE}(?:\.#{PRERELEASE})*)?(?:\+#{BUILD}(?:\.#{BUILD})*)?\z/

      def self.all(git) = names(git).map { new(it) }

      def self.names(git)
        # The ? keeps out a tag named v, since RubyGems reads an empty string as
        # the version 0.
        git.run("tag", "--list", "v?*").split("\n").select { Gem::Version.correct?(it.delete_prefix("v")) }
      end

      def id
        # A branch can have the name of a tag.
        "refs/tags/#{name}"
      end

      alias ref name

      def version = Gem::Version.new(number)

      def prerelease? = version.prerelease?

      def ordering = [version, name]

      def semver = number[SEMVER]

      def gem_version = version.to_s

      private def number = name.delete_prefix("v")
    end
  end
end
