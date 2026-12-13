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

    def short_of(min) = [takes("at least", min)].select { arguments.size < min }

    def past(limit) = limit.beyond(arguments).map { |argument, most| takes("at most", most, at: argument) }

    def properties = @node.entries.filter_map { |entry| entry.name&.then { [it.value, entry] } }

    def property(key) = @node.get(key)&.as_string&.to_s

    def flag?(key) = @node.get(key)&.as_bool == true

    def children? = @node.iter_children.any?

    def children = @node.children&.then { Setting.by_name(it) } || {}

    private def takes(bound, number, at: self) = Fault.at(at, "#{name} takes #{bound} #{number} argument#{'s' unless number == 1}")
  end
end
