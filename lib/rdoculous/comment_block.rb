# frozen_string_literal: true

module RDoculous
  class CommentBlock < Data.define(:lines, :run, :path)
    # RDoc::Comment.parse asks this for the text of the file given in a
    # comment's :include: directive. An example's page shows only what the
    # example's file holds, so an included file reads as empty.
    INCLUDED = -> (_file, _indent) { "" }

    def leads? = RubyLine::BEFORE_CODE.match?(head.join) || apart? || RubyLine::DEFINITION.match?(after)

    def text = RDoc::Comment.parse(unindented, path, line, :ruby, &INCLUDED).first

    private def apart? = RubyLine::UNINDENTED.match?(comment) && RubyLine::BLANK_LINE.match?(after)

    private def unindented = comment.gsub(/^[ \t]+/, "")

    private def comment = head.last(run.size).join

    private def head = lines.take(run.last)

    private def after = lines.drop(run.last).join

    private def line = run.first
  end
end
