# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Origin < Data.define(:markdown, :file)
      def html(root, page:) = reading { markdown.html(root, page:) }

      def reading(&) = HtmlPage::Ambiguity.guard(file, &)
    end
  end
end
