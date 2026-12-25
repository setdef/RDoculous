# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocFiles
    OPTIONS = ".rdoc_options"

    def initialize(folder)
      @folder = folder
      @options = options
    end

    def to_a
      # Given no files, RDoc gathers those under the folder it read its options
      # in.
      RDoc::RDoc.new.tap { it.options = @options }.gather_files([])
    end

    private def options
      Dir.chdir(@folder) { RDoc::Options.load_options }
    rescue RDoc::Error, Psych::Exception => error
      raise Error, "#{OPTIONS} isn't RDoc's options: #{error.message}"
    end
  end
end
