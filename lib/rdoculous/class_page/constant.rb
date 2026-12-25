# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Constant < Member
      def self.title = "Constants"

      def self.listed_sigil = "::"

      def id = code_object.name

      def types
        # RDoc has signatures of attributes and methods only.
        []
      end

      def signed? = false

      private def origin_label = "Included from"

      private def sigil = "::"
    end
  end
end
