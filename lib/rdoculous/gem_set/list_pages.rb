# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class ListPages < Data.define(:list)
      # The page's copy, and the llms.txt.
      TEXTS = [MarkdownFiles::Counterpart.path(Page::MAIN), MarkdownFiles::LlmsTxt::PATH].freeze

      def to_a = [ListPage.new(list:), *TEXTS.map { text(it) }]

      private def text(path) = SiteFile.new(file: ListText.new(list:, path:))
    end
  end
end
