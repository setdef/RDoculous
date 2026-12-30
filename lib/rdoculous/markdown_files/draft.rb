# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Draft < Data.define(:markdown)
      def self.of(document) = new(markdown: Writing.of(document))

      # Cleaning raw HTML can take away the tag that kept its text from being
      # Markdown, so only reading the draft back shows all of its links.
      def final = clean? ? markdown : Draft.of(corrected).final

      private def clean? = Hyperlink.scripts(document).empty?

      private def corrected = document.tap { |root| Hyperlink.scripts(root).each(&:spell) }

      private def document = GitHubMarkdown::CONVERTER.parse(markdown)
    end
  end
end
