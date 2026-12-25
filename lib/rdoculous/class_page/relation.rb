# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Relation < Data.define(:label, :relatives)
      def self.full(label, *code_objects) = new(label:, relatives: code_objects.compact.map { Relative.full(it) })

      def self.short(label, *methods) = new(label:, relatives: methods.compact.map { Relative.short(it) })

      def empty? = relatives.empty?
    end
  end
end
