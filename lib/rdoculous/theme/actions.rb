# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "erb"

module RDoculous
  class Theme
    class Actions < Data.define(:file)
      class None
        def at(_place) = ""
      end

      NONE = None.new

      TEMPLATE = Template.read("theme/actions.html.erb")

      def self.on(file) = file ? new(file:) : NONE

      def at(place) = TEMPLATE.result_with_hash(file:, place:)
    end
  end
end
