# frozen_string_literal: true

module RDoculous
  class Schema
    class Property
      attr_reader :key

      def initialize(rule)
        @key = rule.title
        @type = Type.new(name: rule.word("type"))
      end

      def faults(entry) = @type.faults(key, [entry])
    end
  end
end
