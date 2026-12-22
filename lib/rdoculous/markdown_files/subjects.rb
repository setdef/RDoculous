# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Subjects < Data.define(:run, :paths)
      def all = [*texts, *copies, *indexes]

      private def texts = run.files.map { TextPage.new(file: it, counterpart: of(it)) }

      private def copies = run.copies.map { TextPage.new(file: it.file, counterpart: of(it)) }

      private def indexes = run.indexes.map { IndexPage.new(index: it, counterpart: of(it)) }

      private def of(page) = Counterpart.new(page: page.path, pages: paths)
    end
  end
end
