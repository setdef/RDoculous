# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Setting
    class Properties < Data.define(:node)
      def entries = node.entries.filter_map { |entry| entry.name&.then { [it.value, entry] } }

      def text(key) = node.get(key)&.as_string&.to_s

      def off?(key) = node.get(key)&.as_bool == false

      def key?(key) = node.entry(key) ? true : false
    end
  end
end
