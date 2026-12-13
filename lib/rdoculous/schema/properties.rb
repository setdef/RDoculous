# frozen_string_literal: true

module RDoculous
  class Schema
    class Properties
      def initialize(rules, node:)
        @properties = rules.map { Property.of(it) }.to_h { [it.key, it] }
        @node = node
      end

      def faults(setting) = [*@properties.each_value.flat_map { it.missing(setting) }, *setting.properties.flat_map { |key, entry| faults_of(key, entry) }]

      private def faults_of(key, entry) = @properties.fetch(key) { return [unknown(key, entry)] }.faults(entry)

      private def unknown(key, entry) = Fault.at(entry, @properties.empty? ? "#{@node} can't have a property" : "#{@node} has no property named #{key}")
    end
  end
end
