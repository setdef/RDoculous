# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class UrlAttributes
      SRCSET = "srcset"

      VALUES = { SRCSET => HtmlPage::Srcset }.freeze

      def self.value(name, text) = VALUES.fetch(name, HtmlPage::SingleUrl).new(text:)

      def initialize(allowlist = Allowlist::CONFIG) = @allowlist = allowlist

      def by_element = @allowlist[:protocols].transform_values(&:keys)

      def names = by_element.values.flatten | srcsets

      private def srcsets = @allowlist[:attributes].values.flatten.grep(SRCSET)
    end
  end
end
