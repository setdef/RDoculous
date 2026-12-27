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
      @lookalikes = Set.new
      @anchors = Set.new
    end

    def links = @links.to_a

    def lookalikes = @lookalikes.to_a

    def html(text) = text.tap { HtmlPage::Tag.all(it).each { |tag| note(tag) } }

    def lookalike(html, text) = @lookalikes.merge(HtmlPage::Tag.all(html).flat_map { @tag_links.of(it) }.map { Lookalike.new(link: it, text:) })

    def missing_reference(name) = @links << MissingReference.new(page: @tag_links.page, href: "rdoc-ref:#{name}")

    def anchor(*names) = anchors.merge(names)

    private def note(tag)
      anchor(*tag.anchors)
      @links.merge(@tag_links.of(tag))
    end
  end
end
