# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Sheet < Data.define(:title, :subject, :standing)
      def page = subject.path

      def path = Counterpart.path(page)

      def text
        # The version comes first for a reader who gets only the start of the
        # file.
        Manuscript.new(blocks: [first_line, *subject.blocks]).text
      end

      private def first_line = FirstLine.new(title:, page:, standing:).node
    end
  end
end
