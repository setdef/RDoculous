# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Anchored < Data.define(:url, :destination)
      # The name in a URL's fragment.
      FRAGMENT = /(?<=#).*\z/m

      def to_s = url.sub(FRAGMENT) { destination.anchor(it) }
    end
  end
end
