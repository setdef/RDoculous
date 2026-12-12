# frozen_string_literal: true

module RDoculous
  class Schema
    class Unnamed < Data.define(:name, :owner)
      def faults(settings) = settings.map { Fault.at(it, "#{owner} has no setting named #{name}") }
    end
  end
end
