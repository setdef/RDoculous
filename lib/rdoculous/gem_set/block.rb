# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Block < Data.define(:layer)
      def any? = !named.empty?

      def setting = named.fetch(0)

      def patterns = Patterns.of(setting.strings)

      def cover?(folder) = patterns.cover?(folder)

      def for_the_files_of(head) = layer.with(nodes: setting.nodes, head:)

      private def named = layer.all("gems", 0)
    end
  end
end
