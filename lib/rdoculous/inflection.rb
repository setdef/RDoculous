# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "dry/inflector"

module RDoculous
  module Inflection
    # Dry::Inflector humanizes "widgets/_" as "Widgets/ ".
    SEPARATORS = %w[_ - / .].freeze

    INFLECTOR = Dry::Inflector.new

    WORD_START = /(?<!\S)\p{Ll}/

    def self.anchor_text(name) = humanized(name).gsub(WORD_START, &:upcase)

    def self.humanized(name)
      # Dry::Inflector drops a trailing "_id", so that order_id would show as
      # Order.
      INFLECTOR.humanize(trimmed(name).tr("_-", " "))
    end

    def self.trimmed(name) = name.end_with?(*SEPARATORS) ? trimmed(name.chop) : name
  end
end
