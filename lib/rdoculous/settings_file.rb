# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    PATH = ".config/rdoculous/config.kdl"

    def self.in_folder?(folder) = folder.join(PATH).file?

    def self.in(checkout, **) = new(File.join(checkout.root, PATH), head: checkout.head, **)

    def initialize(file, head:, name: PATH, places: SettingPlaces::OfAProject)
      @file = Pathname(file)
      @head = head
      @name = name
      @places = places
    end

    def settings = alone.settings

    def mistakes = alone.mistakes

    def judgment = Judgment.new(text:, places: @places)

    def layer = SettingsLayer.new(nodes: text.document.nodes, head: @head, file: self)

    def lines(faults) = text.lines(faults)

    private def alone = Alone.new(file: self)

    private def text = Text.new(string: @file.file? ? @file.read : "", name: @name)
  end
end
