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

    def canonical_root = for_a_site.canonical_root

    def for_a_run = loaded.tap { it.override(Overrides.of(it)) }

    def or_defaults
      loaded
      self
    rescue Error => error
      Unreadable.new(error)
    end

    # With the options in RDOCOPT, as in a run.
    private def for_a_site = @for_a_site ||= for_a_run.parse(["--quiet"])
  end
end
