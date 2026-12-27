# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class RDocOptions
    PATH = ".rdoc_options"

    def self.in(folder) = new(Folder.new(folder).text)

    def initialize(text) = @text = text

    def left_out = SetAside.notes(loaded)

    def loaded = @text.empty? ? RDoc::Options.new : Dir.mktmpdir { Folder.new(it).holding(@text).options }

    def title = for_a_site.title

    def main_pages = for_a_site.main_pages

    def pages_folder = for_a_site.pages_folder

    def pages_in(folder) = folder.inside(pages_folder.prefix)

    def canonical_root = for_a_site.canonical_root

    def static_path = for_a_site.static_path

    def for_a_site = @for_a_site ||= ForASite.new(options: loaded)

    def for_a_run = loaded.tap { it.override(Overrides.of(it)) }

    def for_a_choice(folder) = ForAChoice.new(loaded.tap { it.root = Pathname(folder) })

    def or_defaults
      loaded
      self
    rescue Error => error
      Unreadable.new(error)
    end
  end
end
