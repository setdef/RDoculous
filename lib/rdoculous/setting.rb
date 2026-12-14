# frozen_string_literal: true

module RDoculous
  class Setting
    def self.by_name(document) = document.nodes.map { new(it) }.group_by(&:name)

    def initialize(node) = @node = node

    def name = @node.name.value

    def span = @node.span

    def arguments = @node.entries.reject(&:name)

    def string = strings.fetch(0)

    def annotation = arguments.fetch(0).ty&.value

    def strings = arguments.map { it.value.as_string.to_s }

    def properties = @node.entries.filter_map { |entry| entry.name&.then { [it.value, entry] } }

    def property(key) = @node.get(key)&.as_string&.to_s

    def property?(key) = @node.entry(key) ? true : false

    def children? = @node.iter_children.any?

    def children = @node.children&.then { Setting.by_name(it) } || {}
  end
end
