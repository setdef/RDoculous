# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Holders < Data.define(:all)
    NONE = new(all: [])

    def gather(folder)
      pages = folder.pages
      folder.with(pages: pages.reject { holder(it.file) }, groups: folders(pages))
    end

    def folders(pages, rest = nil) = held(pages, rest).map { |holder, inside| holder.folder(inside) }

    def held(pages, rest) = pages.group_by { holder(it.file) || rest }.slice(*all, rest).except(nil)

    def selects?(path) = holder(path)&.selects?(path) || false

    def patterns = all.flat_map(&:patterns)

    def holder(path) = all.find { it.covers?(path) }
  end
end
