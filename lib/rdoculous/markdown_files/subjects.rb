# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Subjects < Data.define(:run, :paths)
      def all = [*texts, *copies, *indexes]

      private def texts = run.files.map { text_page(it.path, it) }

      private def copies = run.copies.map { text_page(it.path, it.file) }

      private def indexes = run.indexes.map { IndexPage.new(index: it, pages: paths) }

      private def text_page(path, file) = TextPage.new(path:, file:, pages: paths)
    end
  end
end
