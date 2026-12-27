# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PageNotes
    attr_reader :anchors

    def initialize(surroundings = Surroundings::NONE)
      @surroundings = surroundings
      @links = Set.new
      @anchors = Hash.new { |all, page| all[page] = Set.new }
    end

    def links = @links.to_a

    def html(page, text) = text.tap { HtmlPage::Tag.all(it).each { |tag| note(page, tag) } }

    def anchor(page, *names) = anchors[page].merge(names)

    def anchor_all(pages) = tap { pages.each { |page, names| anchor(page, *names) } }

    private def note(page, tag)
      anchor(page, *tag.anchors)
      link(page, tag.href)
      images(page, tag.shown)
    end

    private def link(page, href) = (@links << Link.new(page:, href:) if href)

    private def images(page, urls) = urls.select { @surroundings.around?(FileLink.new(url: it, page:)) }.each { @links << OutsideImage.new(page:, href: it) }
  end
end
