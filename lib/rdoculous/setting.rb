# frozen_string_literal: true

module RDoculous
  class Setting
    def self.by_name(document) = document.nodes.map { new(it) }.group_by(&:name)

    def initialize(node) = @node = node

    def name = @node.name.value

    def span = @node.span

    def arguments = @node.entries.reject(&:name)

    def string = arguments.fetch(0).value.as_string.to_s

    def properties = @node.entries.select(&:name)

    def children? = @node.iter_children.any?
  end
end
