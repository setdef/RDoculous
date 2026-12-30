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
      Error.stop(text.misshapen)
      Settings.of(judged(SettingsLayers.new(all: [layer])))
    end

    def layer = SettingsLayer.new(nodes: text.document.nodes, head: @head, file: self)

    def lines(faults) = text.lines(faults)

    private def judged(layers) = layers.tap { stop_at(SumOfLayers.new(layers: it)) }

    private def stop_at(sum) = Error.stop(sum.mistakes(text.wrong_values))

    private def text = Text.new(string: @file.file? ? @file.read : "", name: @name)
  end
end
