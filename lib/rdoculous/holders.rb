# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Holders < Data.define(:all, :rest)
    def initialize(all:, rest: nil) = super

    NONE = new(all: [])

    def gather(folder)
      pages = folder.pages
      folder.with(pages: pages.reject { holder(it.file) }, groups: folders(pages))
    end

    def folders(pages) = held(pages).map { |holder, inside| holder.folder(inside) }

    def selects?(path) = holder(path)&.selects?(path) || false

    def patterns = all.flat_map(&:patterns)

    def holder(path) = all.find { it.covers?(path) } || rest

    private def held(pages) = pages.group_by { holder(it.file) }.slice(*all, *rest)
  end
end
