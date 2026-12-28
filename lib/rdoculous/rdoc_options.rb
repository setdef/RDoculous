# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    PATH = ".rdoc_options"

    def initialize(text) = @text = text

    def listed = [PATH]

    def read(paths) = paths.to_h { [it, @text] }

    def left_out = SetAside.notes(loaded)

    # RDoc reads the file in the current folder, and no other, and finds a fault
    # in exclude only once it needs the patterns.
    def loaded = Worktree.of(self) { Refusal.guard { RDoc::Options.load_options.tap(&:exclude) } }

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
