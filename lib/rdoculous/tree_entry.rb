# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class TreeEntry < Data.define(:mode, :id, :path)
    REGULAR_FILES = %w[100644 100755].freeze

    SUBMODULE = "160000"

    def self.parse(line)
      fields = line.split(/[ \t]/, 4)
      new(mode: fields.fetch(0), id: fields.fetch(2), path: fields.fetch(3))
    end

    def submodule? = mode == SUBMODULE

    def plain? = REGULAR_FILES.include?(mode)
  end
end
