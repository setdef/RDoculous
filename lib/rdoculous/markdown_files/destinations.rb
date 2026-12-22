# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Destinations < Data.define(:pages, :sources)
      def from(page) = Counterpart.new(page:, destinations: self)

      def page?(url) = url.leads_to?(pages)
    end
  end
end
