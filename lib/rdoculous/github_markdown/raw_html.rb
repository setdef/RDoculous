# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RawHtml < Data.define(:node, :html)
      def self.of(node) = new(node:, html: node.literal)

      def lead_from(rendering) = node.literal = HtmlPage::LedUrls.in(html) { |url, attribute| (attribute == "href") ? rendering.href(url) : rendering.lead(url) }
    end
  end
end
