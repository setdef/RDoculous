# frozen_string_literal: true

module RDoculous
  module Placement
    def place(part) = @part = part

    def in_version(path) = File.join(*@part&.folders.to_a, path)

    def class_pages = @part&.class_pages

    def examples? = @part&.examples? || false
  end

  module PlacedStore
    def class_pages = options.class_pages || ClassPages.new(self)

    def class_page(link) = link.class_page(class_pages)
  end

  module PlacedFile
    def in_version = store.options.in_version(full_name)
  end
end

RDoc::TopLevel.prepend(RDoculous::PlacedFile)

RDoc::Options.prepend(RDoculous::Placement)
RDoc::Store.prepend(RDoculous::PlacedStore)
