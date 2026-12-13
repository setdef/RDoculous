# frozen_string_literal: true

module RDoculous
  class Sections < Data.define(:all, :catch_all)
    def initialize(all:, catch_all: all.find(&:catch_all?) || CatchAllSection::PAGES) = super

    DEFAULT = new(all: [])

    def self.of(settings) = new(all: settings.map { Section.of(it) })

    def folders(pages) = held(pages).map { |section, inside| section.folder(inside) }

    private def held(pages) = pages.group_by { holder(it) }.slice(*all, CatchAllSection::PAGES)

    private def holder(page) = all.find { it.holds?(page) } || catch_all
  end
end
