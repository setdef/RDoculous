# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Video < Data.define(:element)
      # What GitHub gives every video of an attachment: a reader starts it,
      # and hears it only after turning the sound on.
      PLAYER = %w[controls muted].freeze

      def screen = attachment? ? give(PLAYER) : element.remove_and_keep_content

      private def attachment? = Attachment.url?(element["src"].to_s)

      private def give(names) = names.each { element[it] = "" unless element.has_attribute?(it) }
    end
  end
end
