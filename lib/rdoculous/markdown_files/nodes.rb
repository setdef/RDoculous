# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "commonmarker"

module RDoculous
  module MarkdownFiles
    module Nodes
      def self.text(string) = Commonmarker::Node.new(:text, content: string)

      def self.code(string) = Commonmarker::Node.new(:code, literal: string)

      def self.fence(info, string) = Commonmarker::Node.new(:code_block, fenced: true, info:, literal: "#{string}\n")

      def self.html(string) = Commonmarker::Node.new(:html_block, literal: "#{string}\n")

      def self.holding(type, nodes, **) = Commonmarker::Node.new(type, **).tap { |node| nodes.each { node.append_child(it) } }

      def self.paragraph(nodes) = holding(:paragraph, nodes)

      def self.sentence(string) = paragraph([text(string)])

      def self.quotation(string) = holding(:block_quote, [sentence(string)])

      def self.heading(level, nodes) = holding(:heading, nodes, level:)

      def self.link(url, nodes) = holding(:link, nodes, url:)

      def self.named_link(url, string) = link(url, [text(string)])

      def self.reference(url, string) = paragraph([named_link(url, string)])

      def self.joined(phrases) = phrases.flat_map { [text(", "), *it] }.drop(1)
    end
  end
end
