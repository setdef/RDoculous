# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OldestVersion < Data.define(:version)
    def self.of(text) = new(Gem::Version.new(text))

    def self.readable?(text) = Gem::Version.correct?(text) && !text.strip.empty?

    def admits?(tag) = tag.version >= version
  end
end
