# frozen_string_literal: true

module RDoculous
  class Theme
    class Folio < Templated
      FOLDER = File.expand_path("folio", __dir__)

      STYLESHEET = "#{FOLDER}/folio.css"

      ASSETS = ["#{FOLDER}/fonts", CodeColors::NOTICE].freeze

      def self.folder = FOLDER

      def self.style_sheets = [CodeColors::STYLE_SHEET, STYLESHEET]

      def self.assets = ASSETS

      def self.preloaded_fonts = %w[fonts/archivo-latin-wght-normal.woff2]
    end
  end
end
