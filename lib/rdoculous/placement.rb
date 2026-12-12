# frozen_string_literal: true

module RDoculous
  module Placement
    def place(folders, class_pages: nil)
      @folders = folders
      @class_pages = class_pages
    end

    def in_version(path) = File.join(*@folders.to_a, path)

    def class_pages = @class_pages
  end

  module PlacedStore
    def class_pages = options.class_pages || ClassPages.new(self)
  end
end

RDoc::Options.prepend(RDoculous::Placement)
RDoc::Store.prepend(RDoculous::PlacedStore)
