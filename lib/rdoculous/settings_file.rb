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

    def initialize(file, head:, name: PATH)
      @file = Pathname(file)
      @head = head
      @name = name
    end

    def settings
      Error.stop(complaints)
      Settings.of(checked(SettingsLayers.new(all: [layer])))
    end

    def complaints = text.complaints

    def layer = SettingsLayer.new(nodes: text.document.nodes, head: @head, file: self)

    def lines(faults) = text.lines(faults)

    private def checked(layers) = layers.tap { Error.stop(it.complaints) }

    private def text = Text.new(string: @file.file? ? @file.read : "", name: @name)
  end
end
