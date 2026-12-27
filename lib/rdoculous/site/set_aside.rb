# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class SetAside < Data.define(:folder, :notes, :aside)
      def self.of(part, aside) = new(folder: part.folder, notes: part.write(aside), aside:)

      def write(site) = notes.tap { Move.new(from: aside, into: OutputPath.new(path: site)).run }
    end
  end
end
