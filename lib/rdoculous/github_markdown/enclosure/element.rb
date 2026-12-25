# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class Element < Data.define(:name, :rules)
        ALONE = %w[br hr img input p source wbr].freeze

        def self.named(name)
          # The end tag of any heading ends a heading of any level, and no other
          # element that a page may have has a digit in its name.
          name.downcase.tr("2-6", "1").then { new(name: it, rules: Rulebook.of(it)) }
        end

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
