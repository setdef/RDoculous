# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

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
