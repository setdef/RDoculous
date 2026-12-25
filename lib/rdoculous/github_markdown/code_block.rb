# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class CodeBlock < Data.define(:node)
      def self.rewrite(root) = all(root).each(&:highlight)

      def self.all(root) = blocks(root).map { new(node: it) }

      def self.blocks(root) = root.walk.select { it.type == :code_block }

      def highlight = (node.replace(highlighted) if language.colored?)

      private def language = Language.of(node.fence_info)

      private def highlighted = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html = (language.ruby? ? ruby : scopes).to_s

      private def ruby = RubyColors.new(text: node.literal, language: language.to_s)

      private def scopes = Scopes.new(node:)
    end
  end
end
