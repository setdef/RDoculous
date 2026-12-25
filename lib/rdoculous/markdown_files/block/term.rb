# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Term < Data.define(:nodes)
        def self.text(string) = new(nodes: [Nodes.text(string)])

        def self.labeled(item, prose) = new(nodes: Nodes.joined([*item.label].map { prose.phrase(it) }))

        def before(blocks) = (blocks.first&.type == :paragraph) ? on_the_line_of(*blocks) : [Nodes.paragraph(nodes), *blocks]

        private def on_the_line_of(paragraph, *blocks) = [Nodes.paragraph([*nodes, Nodes.text(": "), *paragraph.to_a]), *blocks]
      end
    end
  end
end
