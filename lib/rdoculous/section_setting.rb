# frozen_string_literal: true

module RDoculous
  class SectionSetting
    def self.sections(settings, calls) = settings.map { new(it, calls).section }

    def initialize(setting, calls)
      @setting = setting
      @calls = calls.inside(Call.calls_in(setting))
    end

    def section = path&.then { Section.new(title:, pattern: PathPattern.new(text: it), calls: @calls, groups:) } || CatchAllSection.new(title:, calls: @calls, groups:)

    private def title = @setting.strings.first

    private def path = @setting.property("path")

    private def groups = Holders.new(all: SectionSetting.sections(@setting.children.fetch("group", []), @calls))
  end
end
