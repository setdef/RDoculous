# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class FilePage < Data.define(:file, :options)
      def path = main? ? in_version(Page::MAIN) : (RDoc::TopLevel.new(file).http_url if page_file?)

      private def main? = main_file == file

      private def main_file = options.main_page&.then { in_version(it) }

      private def page_file? = FileLink::PAGE.match?(file) && !Url::OUTSIDE.match?(file)

      private def in_version(path) = options.in_version(path)
    end
  end
end
