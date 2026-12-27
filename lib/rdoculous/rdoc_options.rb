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

    attr_reader :left_out

    def initialize(text, left_out: [])
      @text = text
      @left_out = left_out
    end

    def loaded = Dir.mktmpdir { Folder.new(it).holding(@text).options }

    def title = loaded.title

    def for_a_run = loaded.tap { it.override(Overrides.of(it)) }

    def or_defaults
      loaded
      self
    rescue Error => error
      RDocOptions.new("", left_out: ["leaving out RDoc's options, since #{error.message}"])
    end
  end
end
