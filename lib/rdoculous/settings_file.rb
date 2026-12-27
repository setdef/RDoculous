# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    PATH = ".config/rdoculous/config.kdl"

    def self.in_folder?(folder) = folder.join(PATH).file?

    def self.in(checkout) = new(File.join(checkout.root, PATH), head: checkout.head)

    def initialize(file, head:, name: PATH, schema: Schema::SETTINGS)
      @file = file
      @name = name
      @rules = Rules.new(schema:, head:)
    end

    def settings = present? ? read(Text.new(string: File.read(@file), name: @name)) : Settings::DEFAULT

    def present? = File.file?(@file)

    private def read(text) = Settings.of(checked(text.document, text))

    private def checked(document, text) = document.tap { |read| @rules.faults(read).then { text.stop(it) unless it.empty? } }
  end
end
