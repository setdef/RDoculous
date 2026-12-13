# frozen_string_literal: true

module RDoculous
  class Schema
    class RequiredProperty < Property
      def missing(setting) = [Fault.at(setting, "#{setting.name} takes a property named #{key}")].reject { given?(setting) }

      private def given?(setting) = setting.properties.any? { |given, _| given == key }
    end
  end
end
