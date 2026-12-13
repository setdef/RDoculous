# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Rendering < Data.define(:document, :path, :file)
      def self.of(document, formatter) = new(document:, path: formatter.from_path, file: formatter.context)

      def html
        document.targets.each { it.lead_from(self) }
        document.html(page:)
      end

      def href(url) = Href.new(url: lead(url), page:, store:, own: document).to_s

      def lead(url) = PageUrl.new(text: url, path:, file:).from_page.tap { note(it) }

      def root(url) = RootUrl.new(text: url, page:).relative

      def note(url) = store.note_file(FileLink.new(url:, page:))

      private def page = store.options.in_version(path)

      private def store = file.store
    end
  end
end
