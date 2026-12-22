# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Delivery < Data.define(:run, :version)
      def files = edition.sheets.to_h { [it.path, it.text] }

      def left_out = clashes.map { "leaving out the Markdown file of #{it}, since the project's file #{Counterpart.path(it)} has its path" }

      private def edition = Edition.of(run, clashes)

      private def clashes = Clashes.new(run:, version:).pages
    end
  end
end
