# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Group < Data.define(:aref, :kind, :code_objects)
      def heading = "#{aref}-#{title.downcase}"

      def title = kind.title

      def sigil = kind.listed_sigil

      def details = nil

      def members = kind.all(code_objects)

      def empty? = code_objects.empty?
    end
  end
end
