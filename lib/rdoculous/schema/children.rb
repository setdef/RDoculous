# frozen_string_literal: true

module RDoculous
  class Schema
    class Children
      def self.of(rule, owner:) = rule ? new(rule, owner:) : Childless.new(owner)

      def initialize(rule, owner:)
        @nodes = Node.all(rule).to_h { [it.name, it] }
        @owner = owner
      end

      def faults(settings) = settings.flat_map { |name, named| rule(name).faults(named) }

      def faults_in(setting) = faults(setting.children)

      private def rule(name) = @nodes.fetch(name) { Unnamed.new(name:, owner: @owner) }
    end
  end
end
