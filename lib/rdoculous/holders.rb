# frozen_string_literal: true

module RDoculous
  class Holders < Data.define(:all)
    NONE = new(all: [])

    def gather(folder)
      held, loose = folder.pages.partition { holder(it.file) }
      folder.with(pages: loose, groups: folders(held, nil))
    end

    def folders(pages, rest) = held(pages, rest).map { |holder, inside| holder.folder(inside) }

    def held(pages, rest) = pages.group_by { holder(it.file) || rest }.slice(*all, rest)

    def selects?(path) = holder(path)&.selects?(path) || false

    def holder(path) = all.find { it.covers?(path) }
  end
end
