# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Switcher
    class Link < Data.define(:label, :folder, :latest, :current)
      LATEST = " (latest)"

      def self.to(version, latest:, current:)
        folder = version.folder
        new(label: version.label, folder:, latest: folder == latest.folder, current: folder == current&.folder)
      end

      def name = "#{label}#{LATEST if latest}"

      def href(root) = root.join(path).to_s

      def path = folder.join("index.html")
    end
  end
end
