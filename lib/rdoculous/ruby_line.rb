# frozen_string_literal: true

module RDoculous
  module RubyLine
    # Lines that hold only a comment, one after another. A line inside a
    # heredoc that starts with # matches too, though Ruby reads it as part of
    # a string.
    COMMENTS = /^(?:[ \t]*#.*\n?)+/

    # What may come before the code: comments and blank lines, since no line
    # before the code can be inside a string.
    BEFORE_CODE = /\A(?:[ \t]*(?:#.*)?\n)*\z/

    UNINDENTED = /\A(?:#.*\n?)+\z/

    BLANK_LINE = /\A[ \t]*(?:\n|\z)/

    DEFINITION = /\A\s*(?:(?:class|module)\s+[A-Z:]|[A-Z][\w:]*\s*=(?!=))/
  end
end
