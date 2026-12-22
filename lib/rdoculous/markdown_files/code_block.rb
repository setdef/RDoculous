# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class CodeBlock < Data.define(:language, :lines)
      def self.all(lines_by_language) = lines_by_language.map { |language, lines| new(language:, lines:) }.reject(&:empty?).map(&:node)

      def empty? = lines.empty?

      def node = Nodes.fence(language, lines.join("\n"))
    end
  end
end
