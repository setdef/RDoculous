# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class SetAside < Data.define(:folder, :notes, :aside)
      def self.of(part, aside) = new(folder: part.folder, notes: part.write(aside), aside:)

      def write(site) = notes.tap { Dir.children(aside).each { |name| move(name, site) } }

      private def move(name, site) = File.rename(File.join(aside, name), File.join(site, name))
    end
  end
end
