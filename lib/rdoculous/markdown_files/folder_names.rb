# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class FolderNames < Data.define(:folder)
      def title = folder.anchor_text

      def to_a = all.flat_map { FolderNames.own(it) }

      def self.own(folder) = folder.own_pages.map { [it.path, PlainText.of(folder.anchor_text_of(it))] }

      private def all = [*folder.groups, folder].flat_map(&:with_folders_below)
    end
  end
end
