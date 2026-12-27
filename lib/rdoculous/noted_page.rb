# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class NotedPage
    attr_reader :anchors

    def initialize(path, surroundings)
      @tag_links = TagLinks.new(page: path, surroundings:)
      @links = Set.new
      @anchors = Set.new
    end

    def links = @links.to_a

    def html(text) = text.tap { HtmlPage::Tag.all(it).each { |tag| note(tag) } }

    def anchor(*names) = anchors.merge(names)

    private def note(tag)
      anchor(*tag.anchors)
      @links.merge(@tag_links.of(tag))
    end
  end
end
