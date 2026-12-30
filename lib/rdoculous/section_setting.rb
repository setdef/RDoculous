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
      @scope = scope(around)
      @calls = calls.inside(Call.inside(setting, @scope.folders))
    end

    def section = @scope.pattern&.then { Section.new(title:, pattern: it, naming:, groups:, file_rules:) } || CatchAllSection.new(title:, naming:, groups:, file_rules:)

    private def scope(around) = Scope.new(setting: @setting, around:)

    private def naming = Naming.of(@scope.mode, @calls)

    private def title = @setting.strings.first

    private def file_rules = FileRules.of(@setting.properties)

    private def groups = Holders.new(all: Group.sections(@setting.children.fetch("group", []), @calls, @scope.inside))
  end
end
