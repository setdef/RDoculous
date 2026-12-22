# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Clashes < Data.define(:run, :version)
      # Which files the site copies is known only once every page is written,
      # since a page says which files it links to as it is.
      def pages = by_file.slice(*copied).values.to_set

      private def copied = version.copies(linked).keys

      private def linked = by_file.keys & run.linked_files

      private def by_file = run.paths.to_h { [Counterpart.path(it), it] }
    end
  end
end
