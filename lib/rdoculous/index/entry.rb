# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Index
    class Entry < Data.define(:name, :href, :folder, :latest, :semver, :gem_version)
      def self.of(version, latest:) = at(Switcher::Link.to(version, latest:, current: nil), version)

      def self.at(link, version) = new(name: link.label, href: link.path, folder: link.folder, latest: link.latest, semver: version.semver, gem_version: version.gem_version)

      def folder = super.path
    end
  end
end
