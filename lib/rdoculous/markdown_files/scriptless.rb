# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Scriptless
      PAGE = RDoc::Markup::ToHtml.new

      # The backslashes that commonmarker writes before punctuation.
      ESCAPES = /\\(?=[[:punct:]])/

      def self.text(document)
        # Cleaning raw HTML can take away the tag that kept its text from being
        # Markdown, so only reading the file back shows all of its links.
        markdown = document.to_commonmark(options: Manuscript::OPTIONS)
        read = GitHubMarkdown::CONVERTER.parse(markdown)
        spell_scripts(read) ? text(read) : markdown
      end

      def self.spell_scripts(read) = read.walk.select { script?(it) }.each { spell(it) }.any?

      def self.script?(node) = node.type == :link && PAGE.unsafe_url?(node.url)

      # The page has such a link only as the characters that write it.
      def self.spell(link) = link.replace(Nodes.text(source(link)))

      def self.source(link) = link.to_commonmark(options: Manuscript::OPTIONS).chomp.gsub(ESCAPES, "")

      private_class_method :spell_scripts, :script?, :spell, :source
    end
  end
end
