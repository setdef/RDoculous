# frozen_string_literal: true

module RDoculous
  class SectionSetting
    def self.sections(settings, calls, around = Around::TOP) = settings.map { new(it, calls, around).section }

    def initialize(setting, calls, around = Around::TOP)
      @setting = setting
      @calls = calls.inside(Call.calls_in(setting))
      @around = around
    end

    def section = path&.then { Section.new(title:, pattern: PathPattern.new(text: it), naming:, groups:, file_types:) } || CatchAllSection.new(title:, naming:, groups:, file_types:)

    private def naming = Naming.of(mode, @calls)

    private def mode = @setting.property("mode") || @around.mode

    private def title = @setting.strings.first

    private def path = @setting.property("path")

    private def file_types = FileTypes.of(@setting.property("with-files"))

    private def groups = Holders.new(all: SectionSetting.sections(@setting.children.fetch("group", []), @calls, Around.new(mode:)))
  end
end
