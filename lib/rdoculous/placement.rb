# frozen_string_literal: true

module RDoculous
  module Placement
    def place(folder, class_pages: nil)
      @folder = folder
      @class_pages = class_pages
    end

    def folder = @folder || "."

    def in_version(path) = (Pathname(folder) + path).to_s

    def class_pages = @class_pages || ClassPages.new(self)
  end
end

RDoc::Store.prepend(RDoculous::Placement)
