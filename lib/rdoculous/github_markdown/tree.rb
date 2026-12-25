# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Tree
      TARGETS = { link: Link, image: Image, html_block: RawHtml, html_inline: RawHtml }.freeze

      attr_reader :root, :targets

      def initialize(root)
        @root = root
        @nodes = root.walk.group_by(&:type)
        @targets = TARGETS.flat_map { |type, kind| of(type, kind) }
      end

      def headings = nodes(:heading).map { Heading.of(it) }

      def lead_from(rendering) = targets.each { it.lead_from(rendering) }

      private def of(type, kind) = nodes(type).map { kind.of(it) }

      private def nodes(type) = @nodes.fetch(type, [])
    end
  end
end
