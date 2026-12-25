# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module RubyLine
    # A pattern can read these, because no line before the code is in a string.
    BEFORE_CODE = /\A(?:[ \t]*(?:#.*)?\n)*\z/

    UNINDENTED = /\A(?:#.*\n?)+\z/

    BLANK_LINE = /\A[ \t]*(?:\n|\z)/

    DEFINITION = /\A\s*(?:(?:class|module)\s+[A-Z:]|[A-Z][\w:]*\s*=(?!=))/
  end
end
