# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Raw < Data.define(:element)
        # A comment, a script, or a style sheet in raw HTML is there for a
        # browser, and no reader of the page sees it. The allowlist needs the
        # screens, since it lets through any video.
        SANITIZER = GitHubMarkdown::Sanitizer.new(filters: [*GitHubMarkdown::Screen.all, PageUrls.new])

        def nodes(prose) = [shown(prose.counterpart)].reject(&:empty?).map { Nodes.html(it) }

        private def shown(counterpart) = SANITIZER.clean(element.parts.join("\n"), counterpart:).strip
      end
    end
  end
end
