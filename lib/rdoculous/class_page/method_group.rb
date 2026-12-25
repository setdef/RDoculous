# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class MethodGroup < Data.define(:aref, :type, :visibility, :code_objects)
      SIGILS = { "class" => "::", "instance" => "#" }.freeze

      def heading = "#{kind}-methods"

      def details = "#{kind}-method-details"

      def title = "#{visibility unless visibility == :public} #{type} methods".strip.capitalize

      def sigil = SIGILS.fetch(type)

      def members = Routine.all(code_objects)

      def empty? = code_objects.empty?

      private def kind = "#{visibility}-#{type}-#{aref}"
    end
  end
end
