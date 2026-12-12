# frozen_string_literal: true

module RDoculous
  class Schema
    class Childless < Data.define(:name)
      def faults_in(setting) = [Fault.at(setting, "#{name} can't have child nodes")].select { setting.children? }
    end
  end
end
