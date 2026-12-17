# frozen_string_literal: true

module RDoculous
  class Theme
    class Folio < Templated
      def self.basename = "folio"

      def self.preloaded_fonts = %w[fonts/archivo-latin-wght-normal.woff2]
    end
  end
end
