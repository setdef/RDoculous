# frozen_string_literal: true

module RDoculous
  class PatternGrouping < Data.define(:patterns)
    def groups(examples) = Holders.new(all: patterns).held(examples, nil).map { |pattern, inside| ExampleGroup.new(name: pattern&.name, examples: inside) }
  end
end
