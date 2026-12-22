# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class ParagraphTag < Data.define(:node)
      ITEMS = %i[item taskitem].freeze

      def bare? = !(tight_item? || checkbox? || backref?)

      private def tight_item? = ITEMS.include?(parent.type) && parent.parent.list_tight

      private def checkbox? = parent.type == :taskitem && !node.previous_sibling

      private def backref? = parent.type == :footnote_definition && !node.next_sibling

      private def parent = node.parent
    end
  end
end
