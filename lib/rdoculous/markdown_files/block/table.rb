# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Table < Data.define(:element)
        def nodes(prose) = [Nodes.holding(:table, rows.map { it.node(prose, width) }, **shape)]

        private def shape = { alignments:, num_columns: width, num_rows: rows.size, num_nonempty_cells: rows.sum(&:size) }

        private def rows = Row.all(element)

        private def width = rows.map(&:size).max

        private def alignments = Array.new(width) { element.align[it] }
      end
    end
  end
end
