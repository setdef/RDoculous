# frozen_string_literal: true

module RDoculous
  class Theme
    class Folio < Templated
      FOLDER = File.expand_path("folio", __dir__)

      STYLESHEET = "#{FOLDER}/folio.css"

      ASSETS = %w[fonts a11y-syntax-highlighting-license.txt].map { "#{FOLDER}/#{it}" }.freeze

      def self.folder = FOLDER

      def self.style_sheet = STYLESHEET

      def self.assets = ASSETS
    end
  end
end
