# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Call
    REGEX = "regex"

    def self.of(setting) = kind(setting).from(setting.strings, place: setting.place)

    def self.kind(setting) = regex?(setting) ? RegexCall : PathCall

    def self.faults(document) = everywhere(document).select { regex?(it) }.filter_map { RegexCall.fault(it) }

    def self.everywhere(document) = within(SettingsIn.new(document:).by_name)

    def self.within(named) = named.flat_map { |name, settings| (name == "call") ? settings : settings.flat_map { within(it.children) } }

    def self.inside(setting, folders) = setting.children.fetch("call", []).map { of(it).under(folders) }

    def self.regex?(setting) = setting.annotation == REGEX
  end
end
