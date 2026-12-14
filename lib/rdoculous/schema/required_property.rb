# frozen_string_literal: true

module RDoculous
  class Schema
    class RequiredProperty < Property
      def missing(setting) = setting.property?(key) ? [] : [Fault.at(setting, "#{setting.name} needs a property named #{key}")]
    end
  end
end
