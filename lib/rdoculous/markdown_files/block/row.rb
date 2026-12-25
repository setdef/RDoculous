# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Row < Data.define(:texts, :header)
        def self.all(table) = [new(texts: table.header, header: true), *table.body.map { new(texts: it, header: false) }]

        def size = texts.size

        def node(prose, width) = Nodes.holding(:table_row, cells(width).map { Nodes.holding(:table_cell, prose.phrase(it)) }, header:)

        private def cells(width) = Array.new(width) { texts.fetch(it, "") }
      end
    end
  end
end
