# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class MemberSettings < Data.define(:set, :folder, :file)
      def complaints = file.judgment.complaints

      def conflicts = readable? ? layers.conflicts.map { folder.of(it) } : []

      def settings = Settings.of(layers.all).beneath(root_of_the_set, folder.name)

      private def readable? = [file, set.file].all? { it.judgment.readable? }

      private def root_of_the_set = set.outside.canonical_root

      private def layers = MemberLayers.new(set:, own: file.layer)
    end
  end
end
