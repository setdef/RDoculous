# frozen_string_literal: true

require "commonmarker"

module RDoculous
  module MarkdownFiles
    module Nodes
      # Code is always between fences, as code in a list or without a language
      # would otherwise be marked by its indentation alone.
      OPTIONS = GitHubMarkdown::OPTIONS.merge(render: GitHubMarkdown::OPTIONS.fetch(:render).merge(prefer_fenced: true)).freeze

      def self.written(blocks) = holding(:document, blocks).to_commonmark(options: OPTIONS)

      def self.text(string) = Commonmarker::Node.new(:text, content: string)

      def self.code(string) = Commonmarker::Node.new(:code, literal: string)

      def self.fence(info, string) = Commonmarker::Node.new(:code_block, fenced: true, info:, literal: "#{string}\n")

      def self.html(string) = Commonmarker::Node.new(:html_block, literal: "#{string}\n")

      def self.holding(type, nodes, **) = Commonmarker::Node.new(type, **).tap { |node| nodes.each { node.append_child(it) } }

      def self.paragraph(nodes) = holding(:paragraph, nodes)

      def self.heading(level, nodes) = holding(:heading, nodes, level:)

      def self.link(url, nodes) = holding(:link, nodes, url:)

      def self.image(url, alt) = holding(:image, [text(alt)], url:)

      def self.void(attributes) = attributes.key?("src") ? image(attributes.fetch("src"), attributes.fetch("alt", "")) : Commonmarker::Node.new(:linebreak)

      def self.table(alignments, rows) = holding(:table, rows, alignments:, num_columns: alignments.size, num_rows: rows.size, num_nonempty_cells: 0)

      def self.list(type, items) = holding(:list, items.map { item(it) }, type:, start: 1, tight: items.all? { tight?(it) })

      # commonmarker 3.0.1 makes every kind of node by its name but a list's
      # item, so each item is the empty one of a parsed list.
      def self.item(blocks) = Commonmarker.parse("-").first_child.first_child.tap { |item| blocks.each { item.append_child(it) } }

      def self.tight?(blocks) = blocks.count { it.type != :list } < 2

      def self.joined(phrases) = phrases.flat_map { [text(", "), *it] }.drop(1)
    end
  end
end
