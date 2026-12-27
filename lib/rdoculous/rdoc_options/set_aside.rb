# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class SetAside < Data.define(:option, :value, :followed, :reason)
      def self.notes(options) = [theme(options), encoding(options)].filter_map(&:note)

      def self.theme(options) = new("generator_name", options.generator_name, "aliki", "RDoculous has themes of its own")

      def self.encoding(options) = new("encoding", options.encoding&.name, "UTF-8", "a site's pages are in UTF-8")

      def note = ("leaving out #{option}: #{value} in #{PATH}, since #{reason}" unless [nil, followed].include?(value))
    end
  end
end
