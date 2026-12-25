# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Part < Data.define(:chapter, :links)
      def blocks = section.title&.then { Outline.titled(it, content) } || content

      private def section = chapter.section

      private def content = [*Commentary.new(object: section, links:).blocks, *groups]

      private def groups = chapter.groups.flat_map { EntryGroup.new(group: it, links:).blocks }
    end
  end
end
