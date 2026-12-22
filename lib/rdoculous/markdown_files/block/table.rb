# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Table < Data.define(:element)
        def nodes(prose) = [Nodes.table(alignments, rows.map { it.node(prose, width) })]

        private def rows = Row.all(element)

        private def width = rows.map(&:size).max

        private def alignments = Array.new(width) { element.align[it] || :none }
      end
    end
  end
end
