# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Destination < Data.define(:url, :page, :store, :own)
      def anchor(fragment) = reached&.anchor(fragment) || fragment

      private def reached = (page_text unless address.elsewhere?)

      private def page_text = (page == address.target) ? own : file_text

      private def file_text = file&.then { PageText.of(it) }

      private def file = store.find_text_page(address.target)

      private def address = Url.new(text: url, page:)
    end
  end
end
