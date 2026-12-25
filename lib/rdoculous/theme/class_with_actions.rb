# frozen_string_literal: true

require "delegate"

module RDoculous
  class Theme
    class ClassWithActions < SimpleDelegator
      def initialize(klass, actions)
        super(klass)
        @actions = actions
      end

      # Aliki's template writes the description right under the title.
      def description = "#{@actions}#{super}"
    end
  end
end
