# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class SignatureList < Data.define(:members)
      def blocks = members.empty? ? [] : [ItemList.new(type: :bullet, items:).node]

      private def items = members.map { [SignatureLine.new(member: it).node] }
    end
  end
end
