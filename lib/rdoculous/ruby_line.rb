# frozen_string_literal: true

module RDoculous
  module RubyLine
    # What may come before the code: comments and blank lines, since no line
    # before the code can be inside a string.
    BEFORE_CODE = /\A(?:[ \t]*(?:#.*)?\n)*\z/

    UNINDENTED = /\A(?:#.*\n?)+\z/

    BLANK_LINE = /\A[ \t]*(?:\n|\z)/

    DEFINITION = /\A\s*(?:(?:class|module)\s+[A-Z:]|[A-Z][\w:]*\s*=(?!=))/
  end
end
