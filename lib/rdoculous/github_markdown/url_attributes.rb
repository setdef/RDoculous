# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class UrlAttributes
      def initialize(allowlist = Allowlist::CONFIG) = @allowlist = allowlist

      def by_element = @allowlist[:protocols].transform_values(&:keys)

      def names = by_element.values.flatten | srcsets

      private def srcsets = @allowlist[:attributes].values.flatten.grep("srcset")
    end
  end
end
