# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class SetAside < Data.define(:followed, :reason)
      def note(value, given) = ("leaving out #{given}, since #{reason}" unless [nil, followed].include?(value))

      THEME = new(followed: "aliki", reason: "RDoculous has themes of its own")

      ENCODING = new(followed: "UTF-8", reason: "a site's pages are in UTF-8")

      def self.notes(options) = [theme(options), encoding(options)].compact

      def self.theme(options)
        name = options.generator_name
        THEME.note(name, "generator_name: #{name} in #{PATH}")
      end

      def self.encoding(options)
        name = options.encoding&.name
        ENCODING.note(name, "encoding: #{name} in #{PATH}")
      end

      private_class_method :theme, :encoding
    end
  end
end
