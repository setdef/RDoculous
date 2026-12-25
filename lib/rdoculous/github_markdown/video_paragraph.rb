# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class VideoParagraph < Data.define(:node)
      def self.rewrite(root) = all(root).each(&:show)

      def self.all(root) = paragraphs(root).map { new(node: it) }.select(&:video?)

      def self.paragraphs(root) = root.walk.select { it.type == :paragraph }

      def video?
        # GitHub keeps the link when its paragraph has no <p>, as in a tight
        # list, or when the <p> also holds a checkbox or a footnote's way back.
        link_alone? && Attachment.url?(link.url) && ParagraphTag.new(node:).bare?
      end

      def show = node.replace(player)

      private def link_alone? = link.type == :link && !link.next_sibling

      private def link = node.first_child

      private def player = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html
        # HTML doesn't escape any character that Attachment::URL matches.
        %(<video src="#{link.url}" controls muted>#{CONVERTER.to_html(link)}</video>\n)
      end
    end
  end
end
