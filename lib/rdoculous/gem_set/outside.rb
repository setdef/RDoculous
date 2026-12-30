# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Outside < Data.define(:layer)
      # These are about the list, and about each gem that doesn't have its own.
      FOR_EVERY_GEM = %w[theme style-sheet version-index].freeze

      def for_every_gem = layer.only(FOR_EVERY_GEM)

      def settings = Settings.of(layers)

      def conflicts = readable? ? SumOfLayers.new(layers:).mistakes([]) : []

      def canonical_root = settings.canonical_root

      def theme = settings.appearance.theme

      def list_template = layers.file("gem-index")&.template || List::TEMPLATE

      private def readable? = layer.file.judgment.readable?

      private def layers = SettingsLayers.new(all: [layer])
    end
  end
end
