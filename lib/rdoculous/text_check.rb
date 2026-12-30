# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class TextCheck < Data.define(:name, :form, :right)
    ALL = [
      new(name: "tags", form: "the name of a release's tag with one * where its version goes, at the end, such as \"v*\"", right: ReleaseTags::Pattern.method(:readable?)),
      new(name: "oldest-version", form: "a version as RubyGems reads it, such as 1.2.3", right: OldestVersion.method(:readable?)),
      new(name: "canonical-root", form: "the http or https address of a folder, such as https://example.com/docs/", right: WebFolder.method(:address?)),
      new(name: "gems", form: "patterns of folders inside the project's root", right: GemSet::Pattern.method(:inside?)),
    ].freeze

    def faults(document) = SettingsIn.new(document:).anywhere(name).flat_map { |setting| wrong(setting).map { Fault.at(setting, it) } }

    private def wrong(setting) = setting.strings.reject { right.call(it) }.map { complaint(it) }

    private def complaint(text) = "#{name} takes #{form}, and #{text.inspect} isn't one"
  end
end
