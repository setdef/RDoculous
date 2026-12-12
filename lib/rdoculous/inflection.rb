# frozen_string_literal: true

require "active_support/inflector"

module RDoculous
  module Inflection
    # ActiveSupport humanizes "app_" as "App ", and pluralizes that as "App s".
    SEPARATORS = %w[_ - / .].freeze

    def self.title(name, count) = humanized(name).then { (count > 1) ? ActiveSupport::Inflector.pluralize(it) : it }

    def self.forms(phrase) = [ActiveSupport::Inflector.singularize(phrase), ActiveSupport::Inflector.pluralize(phrase)]

    def self.humanized(name) = ActiveSupport::Inflector.humanize(trimmed(name))

    def self.trimmed(name) = name.end_with?(*SEPARATORS) ? trimmed(name.chop) : name
  end
end
