# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class ParagraphTag < Data.define(:node)
      ITEMS = %i[item taskitem].freeze

      def bare? = !(tight_item? || checkbox? || backref?)

      def beside_checkbox? = checkbox? && !tight_item?

      private def tight_item? = ITEMS.include?(parent.type) && parent.parent.list_tight

      private def checkbox? = parent.type == :taskitem && !node.previous_sibling

      private def backref? = parent.type == :footnote_definition && !node.next_sibling

      private def parent = node.parent
    end
  end
end
