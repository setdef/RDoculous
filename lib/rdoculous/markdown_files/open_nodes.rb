# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class OpenNodes
      def initialize = @open = [Nodes.paragraph([])]

      def nodes = @open.first.to_a

      def open(node) = @open.push(node ? add(node) : current)

      def close = @open.pop

      def add(node) = node.tap { current.append_child(it) }

      def write(string) = code? ? current.literal += string : add(Nodes.text(string))

      private def current = @open.last

      private def code? = current.type == :code
    end
  end
end
