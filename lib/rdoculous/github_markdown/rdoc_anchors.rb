# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RDocAnchors
      # RDoc doesn't read shortcodes, so an id that it gives has their names.
      CONVERTER = Commonmarker.new(options: OPTIONS.merge(extension: OPTIONS.fetch(:extension).merge(shortcodes: false)))

      HEADINGS = RDocHeadings.new

      def initialize(text) = @anchors = Nodes.of(CONVERTER.parse(text), :heading).map { HEADINGS.anchors(it) }

      def put_in(root) = root.tap { Nodes.of(root, :heading).zip(numbered) { |heading, anchors| put(anchors.to_a, heading) } }

      private def put(anchors, heading) = anchors.each { it.put_before(heading) }

      private def numbered
        formatter = RDoc::Markup::ToHtml.new.tap(&:start_accepting)
        @anchors.map { |anchors| anchors.map { it.numbered(formatter) } }
      end
    end
  end
end
