# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class VideoParagraph < Data.define(:node)
      ITEMS = %i[item taskitem].freeze

      def self.rewrite(root) = all(root).each(&:show)

      def self.all(root) = paragraphs(root).map { new(node: it) }.select(&:video?)

      def self.paragraphs(root) = root.walk.select { it.type == :paragraph }

      def video? = link_alone? && Attachment.url?(link.url) && !joined?

      def show = node.replace(player)

      private def link_alone? = link.type == :link && !link.next_sibling

      private def link = node.first_child

      # GitHub links a video whose paragraph has no <p> of its own, in a tight
      # list, or whose <p> holds more than the link: a task's checkbox, or a
      # footnote's way back.
      private def joined? = tight_item? || checkbox? || backref?

      private def tight_item? = ITEMS.include?(parent.type) && parent.parent.list_tight

      private def checkbox? = parent.type == :taskitem && !node.previous_sibling

      private def backref? = parent.type == :footnote_definition && !node.next_sibling

      private def parent = node.parent

      private def player = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      # An attachment's URL holds no character that HTML would escape.
      private def html = %(<video src="#{link.url}" controls muted>#{CONVERTER.to_html(link)}</video>\n)
    end
  end
end
