# frozen_string_literal: true

module RDoculous
  class ExampleSettings < Data.define(:groups, :hidden, :trim_titles)
    def self.of(node) = new(groups: patterns(node, "group"), hidden: patterns(node, "hide"), trim_titles: trims?(node))

    def self.patterns(node, name) = Setting.new(node).children.fetch(name, []).map { ExamplePattern.of(it) }

    def self.trims?(node) = node.get("trim-titles")&.as_bool != false

    DEFAULT = new(groups: [], hidden: [], trim_titles: true)

    def grouped(examples) = grouping.groups(examples.select { shown?(it) })

    def grouping = groups.empty? ? FolderGrouping : PatternGrouping.new(patterns: groups)

    def shown?(example) = hidden.none? { it.match?(example.path) }

    def trimming = trim_titles ? TitleTrim : TitleTrim::NONE
  end
end
