# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Catalog < Data.define(:run, :destinations)
      def lists = [*folders, classes].map { PageList.new(names: it, destinations:) }

      private def folders = run.text.folders.map { FolderNames.new(folder: it) }

      private def classes = ClassNames.new(classes: run.classes)
    end
  end
end
