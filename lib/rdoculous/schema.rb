# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "ferro/kdl"

module RDoculous
  class Schema
    FILE = File.expand_path("../../rdoculous.schema.kdl", File.dirname(__FILE__))

    def self.parse(text) = Ferro::Kdl::KdlDocument.parse(text).nodes.fetch(0).then { new(Rule.of(it)) }

    def initialize(document) = @settings = Children.new(document, owner: "RDoculous")

    def faults(document) = @settings.faults(SettingsIn.new(document:).by_name).sort_by(&:place)

    SETTINGS = parse(File.read(FILE))
  end
end
