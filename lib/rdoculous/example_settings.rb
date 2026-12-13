# frozen_string_literal: true

module RDoculous
  class ExampleSettings < Data.define(:groups, :trim_titles)
    def self.of(node) = new(groups: patterns(node, "group"), trim_titles: trims?(node))

    def self.patterns(node, name) = Setting.new(node).children.fetch(name, []).map { ExamplePattern.of(it) }

    def self.trims?(node) = node.get("trim-titles")&.as_bool != false

    DEFAULT = new(groups: [], trim_titles: true)

    def grouped(examples) = grouping.groups(examples)

    def grouping = groups.empty? ? FolderGrouping : PatternGrouping.new(patterns: groups)

    def trimming = trim_titles ? TitleTrim : TitleTrim::NONE
  end
end
