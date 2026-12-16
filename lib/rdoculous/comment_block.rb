# frozen_string_literal: true

module RDoculous
  class CommentBlock < Data.define(:lines, :run, :path)
    def leads? = RubyLine::BEFORE_CODE.match?(head.join) || apart? || RubyLine::DEFINITION.match?(after)

    def text(&including) = RDoc::Comment.parse(unindented, path, line, :ruby, &including).first

    private def apart? = RubyLine::UNINDENTED.match?(comment) && RubyLine::BLANK_LINE.match?(after)

    private def unindented = comment.gsub(/^[ \t]+/, "")

    private def comment = head.last(run.size).join

    private def head = lines.take(run.last)

    private def after = lines.drop(run.last).join

    private def line = run.first
  end
end
