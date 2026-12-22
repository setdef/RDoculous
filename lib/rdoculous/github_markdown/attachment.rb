# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Attachment
      # GitHub writes an attachment's id in lowercase, and shows a URL with
      # capitals in the id as a link.
      URL = %r{\Ahttps://github\.com/user-attachments/assets/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z}

      def self.url?(text) = URL.match?(text)
    end
  end
end
