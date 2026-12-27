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

    def left_out = []

    def loaded = Dir.mktmpdir { Folder.new(it).holding(@text).options }

    def title = loaded.title

    def main_page = loaded.main_page

    def canonical_root = loaded.canonical_root

    def static_path = OptionPaths.new(paths: loaded.static_path)

    def for_a_run = loaded.tap { it.override(Overrides.of(it)) }

    def or_defaults
      loaded
      self
    rescue Error => error
      Unreadable.new(error)
    end
  end
end
