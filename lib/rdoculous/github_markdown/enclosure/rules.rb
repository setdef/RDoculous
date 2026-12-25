# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class Rules < Data.define(:walls, :spares, :passes, :replaces, :needs)
        def initialize(walls: [*Names::CELLS, "table"], spares: Names::FORMATTING, passes: Array.new, replaces: Array.new, needs: Array.new) = super
      end
    end
  end
end
