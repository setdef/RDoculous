# frozen_string_literal: true

module RDoculous
  class Theme
    class Folio < Templated
      FOLDER = File.expand_path("folio", __dir__)

      STYLESHEET = "#{FOLDER}/folio.css"

      ASSETS = ["#{FOLDER}/fonts", CODE_COLORS_LICENSE].freeze

      def self.folder = FOLDER

      def self.style_sheets = [CODE_COLORS, STYLESHEET]

      def self.assets = ASSETS
    end
  end
end
