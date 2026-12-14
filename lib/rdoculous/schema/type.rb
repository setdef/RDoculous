# frozen_string_literal: true

module RDoculous
  class Schema
    class Type < Data.define(:name)
      METHODS = { "string" => :is_string, "boolean" => :is_bool }.freeze

      def faults(owner, entry) = fits?(entry) ? [] : [fault(owner, entry)]

      def self.written(entry) = entry.to_s.strip.delete_prefix("#{entry.name&.value}=")

      private def fault(owner, entry) = Fault.at(entry, "#{owner} takes a #{name}, not #{Type.written(entry)}")

      private def fits?(entry) = entry.value.public_send(METHODS.fetch(name))
    end
  end
end
