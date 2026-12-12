# frozen_string_literal: true

module RDoculous
  class Schema
    class Shape
      def initialize(rule, name:)
        @value = Value.of(rule.optional("value"), name:)
        @properties = Properties.new(rule.parts("prop"), node: name)
        @children = Children.of(rule.optional("children"), owner: name)
      end

      def faults(setting) = [*@properties.faults(setting), *@children.faults_in(setting), *@value.faults(setting)]
    end
  end
end
