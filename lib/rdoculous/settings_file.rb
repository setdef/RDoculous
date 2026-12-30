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
      @head = head
      @name = name
      @rules = Rules.new(schema:, head:)
    end

    def settings = present? ? Settings.of(SettingsLayers.new(all: [layer])) : Settings::DEFAULT

    def layer = SettingsLayer.new(nodes: text.checked(@rules).nodes, head: @head)

    def present? = File.file?(@file)

    private def text = Text.new(string: File.read(@file), name: @name)
  end
end
