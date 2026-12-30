# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Setting
    def self.by_name(document, rank: 0) = document.nodes.map { new(it, rank:) }.group_by(&:name)

    def initialize(node, rank: 0)
      @node = node
      @rank = rank
    end

    def name = @node.name.value

    def span = @node.span

    def place = [@rank, span.begin]

    def arguments = @node.entries.reject(&:name)

    def string = strings.fetch(0)

    def no? = arguments.fetch(0).value.as_bool == false

    def annotation = arguments.fetch(0).ty&.value

    def strings = arguments.map { it.value.as_string.to_s }

    def properties = @node.entries.filter_map { |entry| entry.name&.then { [it.value, entry] } }

    def property(key) = @node.get(key)&.as_string&.to_s

    def off?(key) = @node.get(key)&.as_bool == false

    def property?(key) = @node.entry(key) ? true : false

    def children? = @node.iter_children.any?

    def children = @node.children&.then { Setting.by_name(it, rank: @rank) } || {}
  end
end
