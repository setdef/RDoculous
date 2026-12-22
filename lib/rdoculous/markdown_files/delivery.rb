# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Delivery < Data.define(:run, :version)
      def files = edition.sheets.to_h { [it.path, it.text] }

      def left_out = clashes.map { "leaving out the Markdown file of #{it}, since the project's file #{Counterpart.path(it)} has its path" }

      private def edition = Edition.new(run:, destinations:)

      private def destinations = Destinations.new(pages: run.paths - clashes, sources:)

      private def sources = SourceLinks.new(hosting: version.hosting)

      private def clashes = Clashes.new(run:, version:).pages
    end
  end
end
