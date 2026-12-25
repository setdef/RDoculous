# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Raw < Data.define(:element)
        # The allowlist alone would let through any video and any field.
        SANITIZER = GitHubMarkdown::Sanitizer.new(filters: [*GitHubMarkdown::Screen.all, PageUrls.new])

        def nodes(prose) = [shown(prose.counterpart)].reject(&:empty?).map { Nodes.html(it) }

        private def shown(counterpart) = SANITIZER.clean(element.parts.join("\n"), counterpart:).strip
      end
    end
  end
end
