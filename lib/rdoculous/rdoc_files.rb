# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocFiles
    def initialize(folder, options)
      @folder = folder
      @options = options
    end

    def to_a
      # Given no files, RDoc gathers those under the root.
      RDoc::RDoc.new.tap { it.options = rooted }.gather_files([])
    end

    private def rooted = @options.loaded.tap { it.root = Pathname(@folder) }
  end
end
