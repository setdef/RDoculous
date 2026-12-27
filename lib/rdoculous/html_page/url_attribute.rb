# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class UrlAttribute < Data.define(:element, :name)
      def self.of(element, names) = names.select { element.has_attribute?(it) }.map { new(element:, name: it) }

      def map_urls(&) = element[name] = value.map_urls(&)

      private def value = GitHubMarkdown::UrlAttributes.value(name, text)

      private def text = element[name].to_s
    end
  end
end
