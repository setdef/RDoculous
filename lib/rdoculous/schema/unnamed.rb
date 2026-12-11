# frozen_string_literal: true

module RDoculous
  class Schema
    class Unnamed < Data.define(:name)
      def faults(settings) = settings.map { Fault.at(it, "RDoculous has no setting named #{name}") }
    end
  end
end
