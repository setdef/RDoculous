# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Location < Data.define(:folder, :canonical_root, :shared)
      def self.of(project, shared) = new(canonical_root: project.canonical_root, shared:)

      def initialize(folder: SiteFolder::ROOT, canonical_root: NoCanonicalRoot::NONE, shared: SharedFiles::InTheSite) = super

      def of_version(version, folder) = with(folder:, canonical_root: canonical_root.or(version.rdoc_options.canonical_root))

      def shared_from(prefix) = folder.root_from(prefix).join(*shared.folder.names)

      def address(page) = canonical_root.address(folder, page)
    end
  end
end
