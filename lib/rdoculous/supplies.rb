# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Supplies < Data.define(:static, :signatures)
    SIGNATURES = "sig/**/*.rbs"

    def self.of(version) = new(static: StaticFiles.of(version), signatures: version.read(version.listed.select { Glob.match?(SIGNATURES, it) }))

    def arguments(folder)
      Copy.new(folder).write(signatures)
      static.arguments(folder)
    end

    NONE = new(static: StaticFiles::NONE, signatures: {})
  end
end
