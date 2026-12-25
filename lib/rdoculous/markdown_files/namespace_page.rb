# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class NamespacePage < Data.define(:klass, :counterpart)
      def path = klass.path

      def blocks = Outline.titled("#{klass.type} #{klass.full_name}", [*overview, *parts])

      private def overview = Overview.new(links:, members: chapters.flat_map(&:members)).blocks

      private def parts = chapters.flat_map { Part.new(chapter: it, links:).blocks }

      private def chapters = ClassPage::Chapter.all(klass)

      private def links = Links.new(klass:, counterpart:)
    end
  end
end
