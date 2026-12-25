# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PageNotes
    attr_reader :anchors

    def initialize
      @links = Set.new
      @anchors = Hash.new { |all, page| all[page] = Set.new }
    end

    def links = @links.to_a

    def html(page, text) = text.tap { HtmlPage::Tag.all(it).each { |tag| note(page, tag) } }

    def anchor(page, *names) = anchors[page].merge(names)

    def anchor_all(pages) = tap { pages.each { |page, names| anchor(page, *names) } }

    private def note(page, tag) = anchor(page, *tag.anchors).tap { link(page, tag.href) }

    private def link(page, href) = (@links << Link.new(page:, href:) if href)
  end
end
