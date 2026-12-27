# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Sections < Data.define(:all, :catch_all)
    def initialize(all:, catch_all: all.find(&:catch_all?) || CatchAllSection::PAGES) = super

    DEFAULT = new(all: [])

    def self.of(settings, calls) = with_pages(SectionSetting.sections(settings, calls), CatchAllSection::PAGES.with(naming: Naming::Pages.new(calls:)))

    def self.with_pages(all, pages) = new(all:, catch_all: all.find(&:catch_all?) || pages)

    def folders(pages) = holders.folders(pages, catch_all)

    def selects?(path) = holder(path).selects?(path)

    def names?(path) = holder(path).patterns.any? { it.names?(path) }

    def lists_file?(path) = holder(path).file_rules.lists?(path)

    def reference?(path) = holder(path).file_rules.references?(path)

    private def holder(path) = holders.holder(path) || catch_all

    private def holders = Holders.new(all:)
  end
end
