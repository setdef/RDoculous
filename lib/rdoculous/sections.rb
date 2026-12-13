# frozen_string_literal: true

module RDoculous
  class Sections < Data.define(:all, :catch_all)
    def initialize(all:, catch_all: all.find(&:catch_all?) || CatchAllSection::PAGES) = super

    DEFAULT = new(all: [])

    def self.of(settings, calls) = with_pages(SectionSetting.sections(settings, calls), CatchAllSection::PAGES.with(calls:))

    def self.with_pages(all, pages) = new(all:, catch_all: all.find(&:catch_all?) || pages)

    def folders(pages) = Holders.new(all:).folders(pages, catch_all)

    def lists_file?(path) = !Sources.paged_by_type?(path) && holder(path).file_types.include?(path)

    def sites = Sites.new(sections: all)

    private def holder(path) = all.find { it.covers?(path) } || catch_all
  end
end
