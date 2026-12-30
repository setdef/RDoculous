# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Hyperlink < Data.define(:node)
      PAGE = RDoc::Markup::ToHtml.new

      # The backslashes that commonmarker writes before punctuation.
      ESCAPES = /\\(?=[[:punct:]])/

      def self.all(root) = nodes(root).map { new(node: it) }

      def self.nodes(root) = root.walk.select { it.type == :link }

      def self.scripts(root) = all(root).select(&:script?)

      def url = node.url

      def script? = PAGE.unsafe_url?(url)

      # The page has such a link only as the characters that write it.
      def spell = node.replace(Nodes.text(source))

      def unwrap
        node.to_a.each { node.insert_before(it) }
        node.delete
      end

      private def source = Writing.of(node).chomp.gsub(ESCAPES, "")
    end
  end
end
