# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class LedTree < Data.define(:leading)
      def of(root) = root.tap { [links(it), images(it), raw_html(it)] }

      private def links(root) = Nodes.of(root, :link).each { it.url = leading.href(it.url) }

      private def images(root) = Nodes.of(root, :image).each { it.url = leading.lead(it.url) }

      private def raw_html(root) = (Nodes.of(root, :html_block) + Nodes.of(root, :html_inline)).each { it.literal = led_html(it.literal) }

      private def led_html(html) = HtmlPage::LedUrls.in(html) { |url, attribute| (attribute == "href") ? leading.href(url) : leading.lead(url) }
    end
  end
end
