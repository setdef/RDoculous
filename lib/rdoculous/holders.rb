# frozen_string_literal: true

module RDoculous
  class Holders < Data.define(:all)
    NONE = new(all: [])

    def gather(folder) = folder.pages.partition { holder(it) }.then { |held, loose| folder.with(pages: loose, groups: folders(held, nil)) }

    def folders(pages, rest) = held(pages, rest).map { |holder, inside| holder.folder(inside) }

    def held(pages, rest) = pages.group_by { holder(it) || rest }.slice(*all, rest)

    private def holder(page) = all.find { it.covers?(page.file) }
  end
end
