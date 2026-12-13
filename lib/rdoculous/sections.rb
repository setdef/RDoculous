# frozen_string_literal: true

module RDoculous
  class Sections < Data.define(:all, :catch_all)
    def initialize(all:, catch_all: all.find(&:catch_all?) || CatchAllSection::PAGES) = super

    DEFAULT = new(all: [])

    def self.of(settings, calls) = with_pages(settings.map { SectionSetting.new(it, calls).section }, CatchAllSection::PAGES.with(calls:))

    def self.with_pages(all, pages) = new(all:, catch_all: all.find(&:catch_all?) || pages)

    def folders(pages) = held(pages).map { |section, inside| section.folder(inside) }

    private def held(pages) = pages.group_by { holder(it) }.slice(*all, catch_all)

    private def holder(page) = all.find { it.holds?(page) } || catch_all
  end
end
