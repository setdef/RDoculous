# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Edition < Data.define(:run, :destinations)
      def sheets = pages.map { Sheet.new(title:, subject: it) }

      private def pages = subjects.select { destinations.pages.include?(it.path) }

      private def subjects = [*Subjects.new(run:, destinations:).all, Untold.new(title:)].uniq(&:path)

      private def title = run.store.options.title
    end
  end
end
