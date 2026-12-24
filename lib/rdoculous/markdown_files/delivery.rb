# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Delivery < Data.define(:run, :version, :look)
      def files = all.to_h { [it.path, it.text] }

      def left_out = clashes.map { "leaving out the Markdown file of #{it}, since the project's file #{Counterpart.path(it)} has its path" }

      private def all = edition.then { [*it.sheets, VersionLlmsTxt.new(edition: it, look:)] }

      private def edition = Edition.new(run:, destinations: Destinations.of(version, pages))

      private def pages = run.paths - clashes

      private def clashes = Clashes.new(run:, version:).pages
    end
  end
end
