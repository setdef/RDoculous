# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Notation < Data.define(:member)
      def name = [Nodes.code(member.code), *Remark.new(member:).nodes]

      def codes = [*Nodes.lines("ruby", member.signatures), *Nodes.lines("rbs", member.types)]
    end
  end
end
