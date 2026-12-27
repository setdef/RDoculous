# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RawHtml < Data.define(:node, :html)
      def self.of(node) = new(node:, html: node.literal)

      def lead_from(rendering)
        note_files(rendering)
        node.literal = HtmlPage::LedUrls.in(html) { rendering.root(it) }
      end

      private def note_files(rendering) = HtmlPage::Tag.urls(html).each { rendering.note(rendering.root(it)) }
    end
  end
end
