# frozen_string_literal: true

module RDoculous
  class SectionSetting
    def self.sections(settings, calls) = settings.map { new(it, calls).section }

    def initialize(setting, calls)
      @setting = setting
      @calls = calls.inside(Call.calls_in(setting))
    end

    def section = path&.then { with_path(it) } || CatchAllSection.new(title:, calls: @calls, groups:, file_types:)

    private def with_path(path) = Section.new(title:, pattern: PathPattern.new(text: path), calls: @calls, groups:, file_types:).then { standalone? ? it.standing_alone : it }

    private def title = @setting.strings.first

    private def path = @setting.property("path")

    private def file_types = FileTypes.of(@setting.property("with-files"))

    private def standalone? = @setting.flag?(SiteRoot::STANDALONE)

    private def groups = Holders.new(all: SectionSetting.sections(@setting.children.fetch("group", []), @calls))
  end
end
