# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Rendering < Data.define(:document, :path, :file)
      def self.of(document, formatter) = new(document:, path: formatter.from_path, file: formatter.context)

      def html
        document.lead_from(self)
        document.html
      end

      def href(url) = led(url).to_s

      def link(url) = led(url).link

      def lead(url) = from_page(url).tap { store.note_file_itself(file_link(it)) }

      private def led(url) = Href.new(url: linked(url), page: path, store:, own: document)

      private def linked(url) = from_page(url).tap { store.note_file(file_link(it)) }

      private def from_page(url) = PageUrl.new(text: url, path:, file:).from_page

      private def file_link(url) = FileLink.new(url:, page: path)

      private def store = file.store
    end
  end
end
