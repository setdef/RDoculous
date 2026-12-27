# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SectionSetting
    def self.sections(settings, calls, around = Around::TOP) = settings.map { new(it, calls, around).section }

    def initialize(setting, calls, around = Around::TOP)
      @setting = setting
      @around = around
      @calls = calls.inside(Call.inside(setting, folders))
    end

    private attr_reader :around

    def section = pattern&.then { Section.new(title:, pattern: it, naming:, groups:, file_rules:) } || CatchAllSection.new(title:, naming:, groups:, file_rules:)

    private def naming = Naming.of(mode, @calls)

    private def mode = @setting.property("mode") || around.mode

    private def title = @setting.strings.first

    private def pattern = @setting.property("path")&.then { around.pattern(it) }

    private def file_rules = FileRules.new(listed: FileTypes.of(@setting.property("with-files")), referenced:)

    private def referenced = @setting.off?("reference") ? FileTypes::NONE : EveryFile

    private def folders = pattern&.stem&.folders || []

    private def groups = Holders.new(all: Group.sections(@setting.children.fetch("group", []), @calls, around_groups))

    private def around_groups = Around.new(mode:, folders:)
  end
end
