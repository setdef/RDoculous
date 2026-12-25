# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class CommentPlace < Data.define(:lines, :run)
    def leads? = RubyLine::BEFORE_CODE.match?(head.join) || apart? || RubyLine::DEFINITION.match?(after)

    def opens? = lines.take(line - 1).all? { RubyLine::BLANK_LINE.match?(it) }

    def line = run.first

    def text = head.last(run.size).join

    private def apart? = RubyLine::UNINDENTED.match?(text) && RubyLine::BLANK_LINE.match?(after)

    private def head = lines.take(run.last)

    private def after = lines.drop(run.last).join
  end
end
