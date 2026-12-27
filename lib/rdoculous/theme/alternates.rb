# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Theme
    class Alternates
      def initialize(clashes)
        @clashes = clashes
        @left_out = Set.new
        @drafts = {}
      end

      def of(page) = (MarkdownFiles::Counterpart.beside(page) unless @left_out.include?(page))

      def write(page, &draft)
        @drafts[page] = draft
        yield
      end

      def settle
        # Which files the site copies is known only after the last page, so a
        # page whose Markdown file one of them replaces is written again,
        # without a link to it.
        @left_out = @clashes.pages
        Silence.during { @drafts.fetch_values(*@left_out.to_a).each(&:call) }
      end
    end
  end
end
