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
  end
end

RDoc::Options.prepend(RDoculous::Placement)
RDoc::Store.prepend(RDoculous::PlacedStore)
