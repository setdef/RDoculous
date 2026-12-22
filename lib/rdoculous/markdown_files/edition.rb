# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Edition < Data.define(:run, :paths)
      def self.of(run, clashes) = new(run:, paths: run.paths - clashes)

      def sheets = pages.map { Sheet.new(title:, subject: it) }

      private def pages = subjects.select { paths.include?(it.path) }

      private def subjects = [*Subjects.new(run:, paths:).all, Untold.new(title:)].uniq(&:path)

      private def title = run.store.options.title
    end
  end
end
