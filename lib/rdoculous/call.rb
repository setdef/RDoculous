# frozen_string_literal: true

module RDoculous
  module Call
    REGEX = "regex"

    def self.of(setting) = kind(setting).from(setting.strings, place: setting.span.begin)

    def self.kind(setting) = regex?(setting) ? RegexCall : PathCall

    def self.faults(document) = everywhere(document).select { regex?(it) }.filter_map { RegexCall.fault(it) }

    def self.everywhere(document) = Setting.by_name(document).then { [*it.fetch("call", []), *it.fetch("section", []).flat_map { calls_in(it) }] }

    def self.calls_in(setting) = setting.children.fetch("call", [])

    def self.regex?(setting) = setting.annotation == REGEX
  end
end
