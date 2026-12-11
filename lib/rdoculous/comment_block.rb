# frozen_string_literal: true

module RDoculous
  class CommentBlock < Data.define(:comment, :before, :after, :path)
    # RDoc::Comment.parse asks this for the text of the file given in a
    # comment's :include: directive. An example's page shows only what the
    # example's file holds, so an included file reads as empty.
    INCLUDED = -> (_file, _indent) { "" }

    def self.of(match, path) = new(comment: match[0].to_s, before: match.pre_match, after: match.post_match, path:)

    def leads? = RubyLine::BEFORE_CODE.match?(before) || apart? || RubyLine::DEFINITION.match?(after)

    def text = RDoc::Comment.parse(unindented, path, line, :ruby, &INCLUDED).first

    private def apart? = RubyLine::UNINDENTED.match?(comment) && RubyLine::BLANK_LINE.match?(after)

    private def unindented = comment.gsub(/^[ \t]+/, "")

    private def line = before.count("\n") + 1
  end
end
