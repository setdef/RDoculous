# frozen_string_literal: true

require "dry/inflector"

module RDoculous
  module Inflection
    # Dry::Inflector humanizes "widgets/_" as "Widgets/ ", so the separators at
    # a name's end are dropped first.
    SEPARATORS = %w[_ - / .].freeze

    INFLECTOR = Dry::Inflector.new

    WORD_START = /(?<!\S)\p{Ll}/

    def self.title(name, count) = humanized(name).then { (count > 1) ? INFLECTOR.pluralize(it) : it }

    def self.anchor_text(name) = humanized(name).gsub(WORD_START, &:upcase)

    def self.forms(phrase) = [INFLECTOR.singularize(phrase), INFLECTOR.pluralize(phrase)]

    # Dry::Inflector drops a trailing "_id" as a foreign key's, which would
    # show order_id as Order, so no underscore reaches it.
    def self.humanized(name) = INFLECTOR.humanize(trimmed(name).tr("_-", " "))

    def self.trimmed(name) = name.end_with?(*SEPARATORS) ? trimmed(name.chop) : name
  end
end
