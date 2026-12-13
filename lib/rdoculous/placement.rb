# frozen_string_literal: true

module RDoculous
  module Unplaced
    def self.folders = []

    def self.class_pages = nil

    def self.listing?(_path) = false
  end

  module Placement
    def place(part) = @part = part

    def in_version(path) = File.join(*part.folders, path)

    def class_pages = part.class_pages

    def listing?(path) = part.listing?(path)

    def listing_for?(file) = listing?(in_version(file.relative_name))

    private def part = @part || Unplaced
  end

  module PlacedStore
    def class_pages = options.class_pages || ClassPages.new(self)

    def class_page(link) = link.class_page(class_pages)
  end

  module PlacedFile
    def in_version = store.options.in_version(full_name)
  end
end
