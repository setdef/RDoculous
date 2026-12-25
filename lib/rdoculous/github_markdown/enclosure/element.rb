# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class Element < Data.define(:name)
        ALONE = %w[br hr img input p source wbr].freeze

        FORMATTING = %w[a b code em i s small strike strong tt].freeze

        CELLS = %w[caption td th].freeze

        TABLE_PARTS = ["table", *CELLS, "tbody", "tfoot", "thead", "tr"].freeze

        HEADING = /\Ah[1-6]\z/

        def self.named(name)
          # The end tag of any heading ends a heading of any level.
          new(name: name.downcase.sub(HEADING, "h1"))
        end

        def alone? = ALONE.include?(name)

        def outlasts_its_parent? = FORMATTING.include?(name)

        def stops_the_end_of?(outer) = name == "table" || (CELLS.include?(name) && !outer.table_part?)

        def table_part? = TABLE_PARTS.include?(name)

        def end_tag = "</#{name}>"
      end
    end
  end
end
