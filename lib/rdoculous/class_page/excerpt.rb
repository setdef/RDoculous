# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Excerpt < Data.define(:code_object)
      def self.all(method)
        # RDoc doesn't keep the line of an alias.
        original = method.is_alias_for
        original ? all(original) : [new(code_object: method)].select(&:known?)
      end

      def known? = first.positive?

      def path = code_object.file.relative_name

      def ends = [first, last].uniq

      def name = "#{path}:#{ends.join('-')}"

      private def first = code_object.line.to_i

      private def last = first + code_object.tokens_to_s.count("\n")
    end
  end
end
