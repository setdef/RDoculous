# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "selma"

module RDoculous
  class GitHubMarkdown
    class UrlAttributes
      SRCSET = "srcset"

      VALUES = { SRCSET => HtmlPage::Srcset }.freeze

      def self.value(name, text) = VALUES.fetch(name, HtmlPage::SingleUrl).new(text:)

      def self.with_urls(protocols) = protocols.reject { |_, schemes| schemes == :all }.keys

      def initialize(allowlist = Allowlist::CONFIG) = @by_element = allowlist[:protocols].transform_values { UrlAttributes.with_urls(it) }

      def selector = Selma::Selector.new(match_element: @by_element.flat_map { |element, names| names.map { "#{element}[#{it}]" } }.join(", "))

      def of(element) = @by_element.fetch(element.tag_name).select { element.has_attribute?(it) }.map { HtmlPage::UrlAttribute.new(element:, name: it) }

      def names = @by_element.values.flatten.uniq
    end
  end
end
