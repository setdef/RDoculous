# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class StartTag < Data.define(:text, :element)
        def read(open) = text.tap { open.start(element) }
      end
    end
  end
end
