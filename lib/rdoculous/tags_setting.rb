# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class TagsSetting < Data.define(:setting)
    NAME = "tags"

    def self.in(document) = Setting.by_name(document).fetch(NAME, []).map { new(it) }

    def self.release_tags(document) = self.in(document).first&.release_tags || ReleaseTags::DEFAULT

    def self.faults(document) = self.in(document).flat_map(&:faults)

    def release_tags = ReleaseTags.of(setting.strings)

    def faults = setting.strings.reject { ReleaseTags::Pattern.readable?(it) }.map { fault(it) }

    private def fault(text) = Fault.at(setting, "#{NAME} takes the name of a release's tag with one * where its version goes, at the end, such as \"v*\", and #{text.inspect} isn't one")
  end
end
