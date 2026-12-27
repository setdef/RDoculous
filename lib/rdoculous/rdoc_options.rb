# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class RDocOptions
    PATH = ".rdoc_options"

    def self.in(folder) = File.join(folder, PATH).then { File.file?(it) ? new(File.binread(it)) : NONE }

    def self.load_from(folder)
      # RDoc reads the file in the current folder, and no other, and finds a
      # fault in exclude only once it needs the patterns.
      Dir.chdir(folder) { Refusal.guard { RDoc::Options.load_options.tap(&:exclude) } }
    end

    def initialize(text) = @text = text

    def loaded = Dir.mktmpdir { RDocOptions.load_from(written(it)) }

    private def written(folder) = folder.tap { File.binwrite(File.join(it, PATH), @text) }

    NONE = new("")
  end
end
