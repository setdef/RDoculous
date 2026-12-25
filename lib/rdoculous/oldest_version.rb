# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OldestVersion < Data.define(:version)
    NAME = "oldest-version"

    def self.of(text) = new(Gem::Version.new(text))

    def self.faults(document) = settings(document).reject { readable?(it.string) }.map { fault(it) }

    def self.settings(document) = Setting.by_name(document).fetch(NAME, [])

    def self.fault(setting) = Fault.at(setting, "#{NAME} takes a version as RubyGems reads it, such as 1.2.3, and #{setting.string.inspect} isn't one")

    def self.readable?(text) = Gem::Version.correct?(text) && !text.strip.empty?

    def admits?(tag) = tag.version >= version
  end
end
