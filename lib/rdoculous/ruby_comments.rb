# frozen_string_literal: true

require "prism"

module RDoculous
  class RubyComments < Data.define(:source)
    def blocks(path) = runs.map { CommentBlock.new(place: CommentPlace.new(lines:, run: it), path:) }

    private def runs = numbers.slice_when { |number, following| following != number + 1 }

    private def numbers = comments.map { it.location.start_line }

    private def comments = Prism.parse_comments(source).grep(Prism::InlineComment).reject(&:trailing?)

    private def lines = source.lines
  end
end
