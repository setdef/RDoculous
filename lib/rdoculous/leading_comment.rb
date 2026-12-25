# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class LeadingComment
    RDOC = "rdoc"

    def initialize(source, path, including)
      @including = including
      @comments = RubyComments.new(source: RDoc::Encoding.remove_magic_comment(source))
      @path = path
      @readings = {}
    end

    def text = chosen.text

    def markup
      # RDoc reads a Ruby file's comments in the markup its first one gives.
      chosen.markup || opening.markup || RDOC
    end

    private def chosen = @chosen ||= leading.find(&:text?) || ReadComment::NONE

    private def leading = blocks.select(&:leads?).map { read(it) }

    private def opening = blocks.first.then { it&.opens? ? read(it) : ReadComment::NONE }

    private def read(block) = @readings[block] ||= block.read(&@including)

    private def blocks = @blocks ||= @comments.blocks(@path)

    NONE = ReadComment.new(text: "", markup: RDOC)
  end
end
