# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Mapped < Data.define(:node)
        def html = Table.new(rows:).html

        private def rows = pairs.map { Row.of(it).html }

        private def pairs = node.children.each_slice(2)
      end
    end
  end
end
