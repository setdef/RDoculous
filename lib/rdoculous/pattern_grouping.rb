# frozen_string_literal: true

module RDoculous
  class PatternGrouping < Data.define(:patterns)
    def groups(examples) = in_order(by_pattern(examples))

    private def in_order(grouped) = [*patterns, nil].filter_map { group(it, grouped[it]) }

    private def by_pattern(examples) = examples.group_by { |example| patterns.find { it.match?(example.path) } }

    private def group(pattern, examples) = examples&.then { ExampleGroup.new(name: pattern&.name, examples: it) }
  end
end
