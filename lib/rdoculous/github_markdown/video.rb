# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Video < Data.define(:element)
      PLAYER = %w[controls muted].freeze

      def screen = attachment? ? give(PLAYER) : element.remove_and_keep_content

      private def attachment? = Attachment.url?(element["src"].to_s)

      private def give(names) = names.each { element[it] = "" unless element.has_attribute?(it) }
    end
  end
end
