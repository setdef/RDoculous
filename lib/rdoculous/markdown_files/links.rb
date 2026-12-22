# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Links < Data.define(:klass, :counterpart)
      def to(path, nodes) = Nodes.link(counterpart.of(klass.aref_to(path)), nodes)

      def source(excerpt) = counterpart.sources.lines(excerpt)

      def prose = Prose.of(klass, counterpart)
    end
  end
end
