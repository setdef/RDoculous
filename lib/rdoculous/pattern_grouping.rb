# frozen_string_literal: true

module RDoculous
  class PatternGrouping < Data.define(:patterns)
    def groups(examples) = in_order(by_pattern(examples)).map { |pattern, inside| ExampleGroup.new(name: pattern&.name, examples: inside) }

    private def in_order(grouped) = grouped.slice(*patterns, nil)

    private def by_pattern(examples) = examples.group_by { |example| patterns.find { it.match?(example.path) } }
  end
end
