# frozen_string_literal: true

module RDoculous
  class Schema
    class Valueless < Data.define(:name)
      def faults(setting) = setting.arguments.map { Fault.at(it, "#{name} can't have an argument") }
    end
  end
end
