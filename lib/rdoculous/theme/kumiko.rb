# frozen_string_literal: true

module RDoculous
  class Theme
    class Kumiko < Templated
      def self.basename = "kumiko"

      def self.scripts = [*super, "#{folder}/kumiko.js"]

      def self.preloaded_fonts = %w[fonts/zen-kaku-gothic-new-latin-400-normal.woff2]
    end
  end
end
