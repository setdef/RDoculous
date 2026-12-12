# frozen_string_literal: true

module RDoculous
  class Schema
    class Type < Data.define(:name)
      METHODS = { "string" => :is_string, "boolean" => :is_bool }.freeze

      def faults(setting) = setting.arguments.reject { fits?(it) }.map { fault(setting, it) }

      private def fault(setting, argument) = Fault.at(argument, "#{setting.name} takes a #{name}, not #{argument.to_s.strip}")

      private def fits?(argument) = argument.value.public_send(METHODS.fetch(name))
    end
  end
end
