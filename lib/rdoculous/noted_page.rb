# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class NotedPage
    attr_reader :anchors

    def initialize(path, surroundings)
      @path = path
      @surroundings = surroundings
      @links = Set.new
      @anchors = Set.new
    end

    def links = @links.to_a

    def html(text) = text.tap { HtmlPage::Tag.all(it).each { |tag| note(tag) } }

    def anchor(*names) = anchors.merge(names)

    private def note(tag)
      anchor(*tag.anchors)
      @links.merge(links_of(tag))
    end

    private def links_of(tag) = link(tag.href) + images(tag.shown)

    private def link(href) = href ? [Link.new(page: @path, href:)] : []

    private def images(urls) = urls.select { @surroundings.around?(FileLink.new(url: it, page: @path)) }.map { OutsideImage.new(page: @path, href: it) }
  end
end
