# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Attachment
      # GitHub shows a URL with capitals in the id as a link, not as a video.
      URL = %r{\Ahttps://github\.com/user-attachments/assets/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z}

      def self.url?(text) = URL.match?(text)
    end
  end
end
