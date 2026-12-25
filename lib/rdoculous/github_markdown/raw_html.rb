# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RawHtml < Data.define(:html)
      def self.of(node) = new(html: node.literal)

      def lead_from(rendering) = HtmlPage::Tag.urls(html).each { rendering.note(rendering.root(it)) }
    end
  end
end
