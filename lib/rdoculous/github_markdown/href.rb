# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Href < Data.define(:url, :page, :store, :own)
      def to_s = Anchored.new(url: link, destination: Destination.new(url:, page:, store:, own:)).to_s

      def link = store.linked_page(file_link) || url

      private def file_link = FileLink.new(url:, page:)
    end
  end
end
