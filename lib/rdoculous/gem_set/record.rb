# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Record < Data.define(:name, :summary, :latest_version)
      PATH = "rdoculous.json"

      def self.of(look) = new(name: look.name, summary: look.summary, latest_version: look.switcher.latest_label)

      def self.in(site, or_else:)
        new(**JsonFile.new(path: File.join(site, PATH)).read)
      rescue SystemCallError, JSON::ParserError, ArgumentError, TypeError
        # Only a site can say which versions it has, and one that a script or an
        # earlier release built doesn't.
        new(name: or_else, summary: nil, latest_version: nil)
      end

      def path = PATH

      def text = JSON.generate(to_h)

      def entry(folder) = Entry.new(name:, summary:, latest_version:, folder:)
    end
  end
end
