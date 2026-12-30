# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Setting
    class Arguments < Data.define(:node)
      def entries = node.entries.reject(&:name)

      def strings = entries.map { it.value.as_string.to_s }

      def no? = first.value.as_bool == false

      def annotation = first.ty&.value

      private def first = entries.fetch(0)
    end
  end
end
