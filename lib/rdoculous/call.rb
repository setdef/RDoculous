# frozen_string_literal: true

module RDoculous
  module Call
    REGEX = "regex"

    def self.of(setting) = kind(setting).from(setting.strings, place: setting.span.begin)

    def self.kind(setting) = regex?(setting) ? RegexCall : PathCall

    def self.faults(document) = everywhere(document).select { regex?(it) }.filter_map { RegexCall.fault(it) }

    def self.everywhere(document) = within(Setting.by_name(document))

    def self.within(named) = named.flat_map { |name, settings| (name == "call") ? settings : settings.flat_map { within(it.children) } }

    def self.inside(setting, folders) = setting.children.fetch("call", []).map { of(it).within(folders) }

    def self.regex?(setting) = setting.annotation == REGEX
  end
end
