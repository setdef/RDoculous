# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FileRules < Data.define(:listed, :referenced)
    def self.of(properties) = new(listed: FileTypes.of(properties.text("with-files")), referenced: properties.off?("reference") ? FileTypes::NONE : EveryFile)

    def initialize(listed: FileTypes::NONE, referenced: EveryFile) = super

    DEFAULT = new

    def lists?(path) = listed.include?(path)

    def references?(path) = referenced.include?(path)
  end
end
