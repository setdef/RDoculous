# frozen_string_literal: true

module RDoculous
  class SectionSetting
    def self.sections(settings, calls, around = Around::TOP) = settings.map { new(it, calls, around).section }

    def initialize(setting, calls, around = Around::TOP)
      @setting = setting
      @calls = calls.inside(Call.calls_in(setting))
      @around = around
    end

    def section = pattern&.then { Section.new(title:, pattern: it, naming:, groups:, file_types:) } || CatchAllSection.new(title:, naming:, groups:, file_types:)

    private def naming = Naming.of(mode, @calls)

    private def mode = @setting.property("mode") || @around.mode

    private def title = @setting.strings.first

    private def pattern = @setting.property("path")&.then { @around.pattern(it) }

    private def file_types = FileTypes.of(@setting.property("with-files"))

    private def groups = Holders.new(all: SectionSetting.sections(@setting.children.fetch("group", []), @calls, around_groups))

    private def around_groups = Around.new(mode:, folders: pattern&.folders || [])
  end
end
