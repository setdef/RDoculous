# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class EndTag < Data.define(:text, :element)
        def read(open) = open.finish(element) ? text : ""
      end
    end
  end
end
