# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class RelativeName < Data.define(:relative, :links)
      def nodes = [linked || code, *note]

      private def linked = relative.path&.then { links.to(it, [code]) }

      private def code = Nodes.code(relative.name)

      private def note = [relative.note].compact.map { Nodes.text(" (#{it})") }
    end
  end
end
