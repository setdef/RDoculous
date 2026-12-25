# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Signature < Data.define(:name, :call, :result)
      RESULT = /(?<call>.*\S)\s+(?:->|=>|→)\s+(?<result>.*)/

      RECEIVER = /\w+\./

      def self.of(name, line) = divided(name, line.strip.then { it.delete_prefix(it[RECEIVER].to_s) })

      def self.divided(name, text)
        parts = RESULT.match(text)
        parts ? new(name:, call: parts[:call], result: parts[:result]) : new(name:, call: text, result: nil)
      end

      private_class_method :divided

      def to_s = [call, result].compact.join(" -> ")

      def named? = call.start_with?(name)

      def arguments = call.delete_prefix(name)
    end
  end
end
