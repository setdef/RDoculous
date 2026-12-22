# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Outline
      def self.titled(string, blocks) = headed([Nodes.text(string)], blocks)

      def self.headed(nodes, blocks)
        Headings.new(blocks:).move(1)
        [Nodes.heading(Headings::HIGHEST, nodes), *blocks]
      end

      def self.sections(blocks_by_title) = blocks_by_title.reject { |_title, blocks| blocks.empty? }.flat_map { |title, blocks| titled(title, blocks) }
    end
  end
end
