# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class EntryGroup < Data.define(:group, :links)
      def blocks = Outline.titled(group.title, entries)

      private def entries = group.members.flat_map { Entry.new(member: it, links:).blocks }
    end
  end
end
