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
        document.html(page: path)
      end

      def href(url) = led(url).to_s

      def link(url) = led(url).link

      def lead(url) = PageUrl.new(text: url, path:, file:).from_page.tap { note(it) }

      def root(url) = RootUrl.new(text: url, page: path).relative

      def note(url) = store.note_file(FileLink.new(url:, page: path))

      private def led(url) = Href.new(url: lead(url), page: path, store:, own: document)

      private def store = file.store
    end
  end
end
