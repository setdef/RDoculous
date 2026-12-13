# frozen_string_literal: true

module RDoculous
  class SectionSetting
    def initialize(setting, calls)
      @setting = setting
      @calls = calls.inside(Call.calls_in(setting))
    end

    def section = path&.then { Section.new(title:, pattern: PathPattern.new(text: it), calls: @calls) } || CatchAllSection.new(title:, calls: @calls)

    private def title = @setting.strings.first

    private def path = @setting.property("path")
  end
end
