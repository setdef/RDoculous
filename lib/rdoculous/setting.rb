# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Setting
    def initialize(node, rank: 0)
      @node = node
      @rank = rank
    end

    def name = @node.name.value

    def span = @node.span

    def place = [@rank, span.begin]

    def arguments = Arguments.new(node: @node)

    def string = strings.fetch(0)

    def strings = arguments.strings

    def properties = Properties.new(node: @node)

    def children = SettingsIn.new(document: self, rank: @rank).by_name

    def nodes = @node.children&.nodes.to_a
  end
end
