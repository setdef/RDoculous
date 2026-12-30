# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# The settings that a text gives.
module WrittenSettings
  def self.of(text, head: nil) = RDoculous::Settings.of(RDoculous::SettingsLayers.new(all: [layer(text, head:)]))

  def self.layer(text, head: nil) = RDoculous::SettingsLayer.new(nodes: Ferro::Kdl::KdlDocument.parse(text).nodes, head:, file: nil)
end
