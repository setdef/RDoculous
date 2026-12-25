# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class Element < Data.define(:name, :rules)
        ALONE = %w[br hr img input p source wbr].freeze

        # The end tag of any heading ends a heading of any level.
        HEADING = /\Ah[1-6]\z/

        def self.named(name) = name.downcase.sub(HEADING, "h1").then { new(name: it, rules: Rulebook.of(it)) }

        def alone? = ALONE.include?(name)

        def stopped_by?(inner) = rules.walls.include?(inner.name)

        def spares?(inner) = rules.spares.include?(inner.name)

        def passes?(outer) = rules.passes.include?(outer.name)

        def replaces?(outer) = rules.replaces.include?(outer.name)

        def fits?(open) = (rules.needs - open.map(&:name)).empty?

        def end_tag = "</#{name}>"
      end
    end
  end
end
