# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Sheet < Data.define(:title, :subject)
      def page = subject.path

      def path = Counterpart.path(page)

      def text = Manuscript.new(blocks: [version_line, *subject.blocks]).text

      # The version is the first thing in the file, for a reader who gets only
      # the start of it, and the line leads to the rest of the docs.
      private def version_line = Nodes.reference(first_page, "#{title} documentation")

      private def first_page = RDoc::Markup::ToHtml.gen_relative_url(page, Counterpart.path(Page::MAIN))
    end
  end
end
