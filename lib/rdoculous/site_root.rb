# frozen_string_literal: true

module RDoculous
  class SiteRoot < Data.define(:setting)
    STANDALONE = "standalone"

    COMPLAINT = "a section with #{STANDALONE}=#true takes a path that starts with a folder, such as examples/**"

    def self.faults(document) = Setting.by_name(document).fetch("section", []).filter_map { new(setting: it).fault }

    def fault = (Fault.at(setting, COMPLAINT) if setting.flag?(STANDALONE) && rootless?)

    private def rootless? = pattern.folders.empty?

    private def pattern = PathPattern.new(text: setting.property("path").to_s)
  end
end
