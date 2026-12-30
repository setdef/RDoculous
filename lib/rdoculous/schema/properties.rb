# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Properties
      def initialize(rules, node:)
        @properties = rules.map { Property.of(it) }.to_h { [it.key, it] }
        @node = node
      end

      def faults(setting) = [*@properties.each_value.flat_map { it.missing(setting) }, *setting.properties.entries.flat_map { |key, entry| faults_of(key, entry) }]

      private def faults_of(key, entry) = @properties.fetch(key) { return [unknown(key, entry)] }.faults(entry)

      private def unknown(key, entry) = Fault.at(entry, @properties.empty? ? "#{@node} can't have a property" : "#{@node} has no property named #{key}")
    end
  end
end
