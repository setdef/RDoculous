# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class InlineHtml
      class Span < Data.define(:name, :href)
        # Markdown has no node for sup, which RDoc writes around a link to a
        # footnote.
        TYPES = { "code" => :code, "del" => :strikethrough, "em" => :emph, "strong" => :strong }.freeze

        def self.of(element) = HtmlPage::Tag.of(element).then { new(name: it.name, href: it.href) }

        def node(counterpart) = link(counterpart) || marked

        private def link(counterpart) = href&.then { Nodes.link(counterpart.of(it), []) }

        private def marked = TYPES[name]&.then { Commonmarker::Node.new(it) }
      end
    end
  end
end
